package dev.bosz.ceilingcanvas.storage

import dev.bosz.ceilingcanvas.commands.EditorState
import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.CompletableDeferred
import kotlinx.coroutines.CoroutineExceptionHandler
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.cancel
import kotlinx.coroutines.channels.Channel
import kotlinx.coroutines.channels.ClosedReceiveChannelException
import kotlinx.coroutines.launch
import kotlinx.coroutines.withTimeoutOrNull
import java.util.concurrent.ConcurrentLinkedQueue
import java.util.concurrent.atomic.AtomicReference

/**
 * Tự lưu: nhận [EditorState] mới, nối phần nhật ký chưa lưu ngay trên luồng IO (đúng thứ tự),
 * chụp ảnh sau [quietMs] yên lặng hoặc khi [flush]. Không nén giữa phiên (nén chỉ khi mở, xem [ProjectOpener]).
 * Giả định: mỗi trạng thái mới là phần nối dài của nhật ký trạng thái trước; số sự kiện trong kho luôn bằng số đã nối.
 */
class AutosaveCoordinator internal constructor(
    private val repository: ProjectRepository,
    private val projectId: String,
    startPersisted: Int,
    private val quietMs: Long,
    private val onProblem: (String) -> Unit,
    private val scope: CoroutineScope,
) {
    private val wake = Channel<Unit>(Channel.CONFLATED)
    private val latest = AtomicReference<EditorState?>(null)
    private val flushRequests = ConcurrentLinkedQueue<CompletableDeferred<Unit>>()

    @Volatile
    private var seenSize = startPersisted

    @Volatile
    private var persisted = startPersisted

    @Volatile
    private var broken = false

    private var dirty = false

    internal val persistedCount: Int get() = persisted

    init {
        scope.launch {
            try {
                work()
            } catch (e: ClosedReceiveChannelException) {
                // close() đã đóng kênh: kết thúc êm, không phải lỗi
            }
        }
    }

    /** Không chặn: chỉ ghi nhớ trạng thái mới nhất nếu nhật ký dài thêm. */
    fun submit(state: EditorState) {
        if (broken) return
        val size = state.log.size
        if (size == seenSize) return
        seenSize = size
        latest.set(state)
        wake.trySend(Unit)
    }

    /** Không chặn: yêu cầu nối nốt và chụp ảnh ngay. */
    fun flush() {
        requestFlush()
    }

    fun close() {
        scope.cancel()
        wake.close()
        while (true) {
            val d = flushRequests.poll() ?: break
            d.complete(Unit)
        }
    }

    internal fun requestFlush(): CompletableDeferred<Unit> {
        val d = CompletableDeferred<Unit>()
        flushRequests.add(d)
        wake.trySend(Unit)
        return d
    }

    internal suspend fun flushAndAwait() {
        requestFlush().await()
    }

    private suspend fun work() {
        while (true) {
            wake.receive()
            while (true) {
                syncEvents()
                if (flushRequests.isNotEmpty()) break
                val again = withTimeoutOrNull(quietMs) { wake.receive() }
                if (again == null) {
                    syncEvents()
                    break
                }
            }
            val pending = ArrayList<CompletableDeferred<Unit>>()
            while (true) {
                val d = flushRequests.poll() ?: break
                pending.add(d)
            }
            syncEvents()
            snapshotIfNeeded()
            for (d in pending) d.complete(Unit)
        }
    }

    private suspend fun syncEvents() {
        if (broken) return
        val s = latest.get() ?: return
        val total = s.log.size
        if (total <= persisted) return
        val delta = s.log.subList(persisted, total).toList()
        try {
            val r = repository.append(projectId, delta)
            if (r.eventCount != total) {
                broken = true
                onProblem("Số sự kiện trong kho (${r.eventCount}) lệch với bộ nhớ ($total); dừng tự lưu")
                return
            }
            persisted = total
            dirty = true
        } catch (e: CancellationException) {
            throw e
        } catch (e: Exception) {
            onProblem("Không nối được ${delta.size} sự kiện: ${e.message}")
        }
    }

    private suspend fun snapshotIfNeeded() {
        if (broken || !dirty) return
        val s = latest.get() ?: return
        if (s.log.size != persisted) return
        try {
            if (repository.saveSnapshot(projectId, s.document, persisted)) {
                dirty = false
            } else {
                onProblem("Không chụp được ảnh: không thấy dự án $projectId")
            }
        } catch (e: CancellationException) {
            throw e
        } catch (e: Exception) {
            onProblem("Không chụp được ảnh: ${e.message}")
        }
    }

    companion object {
        const val DEFAULT_QUIET_MS: Long = 1000L

        fun create(
            repository: ProjectRepository,
            projectId: String,
            start: EditorState,
            quietMs: Long = DEFAULT_QUIET_MS,
            onProblem: (String) -> Unit = {},
        ): AutosaveCoordinator = AutosaveCoordinator(
            repository,
            projectId,
            start.log.size,
            quietMs,
            onProblem,
            CoroutineScope(
                SupervisorJob() + Dispatchers.IO +
                    CoroutineExceptionHandler { _, e -> onProblem("Tự lưu gặp lỗi không lường trước: ${e.message}") },
            ),
        )
    }
}
