package dev.bosz.ceilingcanvas.canvas

import android.content.Context
import android.util.Log
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import dev.bosz.ceilingcanvas.storage.OpenedProject
import dev.bosz.ceilingcanvas.storage.ProjectManager
import dev.bosz.ceilingcanvas.storage.ProjectStorage
import dev.bosz.ceilingcanvas.storage.ProjectSummary
import dev.bosz.ceilingcanvas.proposal.PreviewReplayEngine
import dev.bosz.ceilingcanvas.proposal.PreviewReplayResult
import dev.bosz.ceilingcanvas.proposal.PreviewSession
import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.launch

/**
 * Phiên làm việc toàn tiến trình: giữ trạng thái giao diện (sống qua việc Activity tạo lại), danh sách dự án
 * và nối tự lưu vào kho qua [ProjectManager]. Tải và chuyển dự án chạy ở phạm vi tiến trình, không gắn với composition.
 * Nếu kho lỗi thì dùng tài liệu mẫu trong bộ nhớ (không lưu).
 */
object ProjectSession {
    private const val TAG = "CC_SESSION"
    private val scope = CoroutineScope(SupervisorJob() + Dispatchers.Default)
    private val gate = ProjectSessionGate()
    private var started = false

    @Volatile
    private var manager: ProjectManager? = null

    var ui by mutableStateOf<CanvasUiState?>(null)
        private set

    var projects by mutableStateOf<List<ProjectSummary>>(emptyList())
        private set

    var currentId by mutableStateOf<String?>(null)
        private set

    fun start(context: Context) {
        if (started) return
        started = true
        val app = context.applicationContext
        scope.launch {
            try {
                val repo = ProjectStorage.repository(app)
                val m = ProjectManager(repo, { CanvasController.initial().document }, onProblem = { Log.w(TAG, it) })
                val opened = m.start()
                manager = m
                show(opened)
                projects = m.list()
            } catch (e: CancellationException) {
                throw e
            } catch (e: Exception) {
                Log.w(TAG, "Không mở được kho lưu trữ: ${e.message}; chạy không lưu")
                val initial = CanvasController.initial()
                gate.initialize(null, initial) {
                    currentId = null
                    ui = initial
                }
            }
        }
    }

    fun update(expectedProjectId: String?, expected: CanvasUiState, next: CanvasUiState) {
        val accepted = gate.update(expectedProjectId, expected, next) { published ->
            ui = published
            manager?.submit(published.editor)
        }
        if (!accepted) Log.w(TAG, "bỏ qua cập nhật stale hoặc đang chuyển dự án")
    }

    /** Replay rồi publish nguyên tử tại gate; Applied không đồng nghĩa Persisted. */
    fun applyPreview(session: PreviewSession): PreviewApplyStatus {
        val m = manager ?: return PreviewApplyStatus.NO_ACTIVE_PROJECT
        val replay = PreviewReplayEngine.replay(session.preview)
        if (replay !is PreviewReplayResult.Replayed) {
            Log.w(TAG, "Preview replay bị từ chối: $replay")
            return PreviewApplyStatus.REPLAY_REJECTED
        }
        return gate.applyPreview(session, replay.state, m.currentId) { published ->
            ui = published
            m.submit(published.editor)
        }
    }

    fun flush() {
        manager?.flush()
    }

    fun refreshProjects() {
        val m = manager ?: return
        scope.launch {
            try {
                projects = m.list()
            } catch (e: CancellationException) {
                throw e
            } catch (e: Exception) {
                Log.w(TAG, "Không đọc được danh sách dự án: ${e.message}")
            }
        }
    }

    fun openProject(id: String) = switchTo { it.open(id) }

    fun createProject() = switchTo { it.create() }

    fun deleteProject(id: String) = switchTo { it.delete(id).replacement }

    fun renameProject(id: String, name: String) {
        val m = manager ?: return
        scope.launch {
            try {
                m.rename(id, name)
                projects = m.list()
            } catch (e: CancellationException) {
                throw e
            } catch (e: Exception) {
                Log.w(TAG, "Không đổi được tên dự án: ${e.message}")
            }
        }
    }

    private fun switchTo(block: suspend (ProjectManager) -> OpenedProject?) {
        val m = manager ?: return
        if (!gate.beginSwitch()) return
        scope.launch {
            try {
                val opened = block(m)
                if (opened != null) publishSwitch(opened)
                projects = m.list()
            } catch (e: CancellationException) {
                throw e
            } catch (e: Exception) {
                Log.w(TAG, "Chuyển dự án lỗi: ${e.message}")
            } finally {
                gate.endSwitch()
            }
        }
    }

    private fun show(opened: OpenedProject) {
        opened.note?.let { Log.i(TAG, it) }
        Log.i(TAG, "mở dự án ${opened.id}: ${opened.state.log.size} sự kiện, ${opened.state.document.allNodes().size} nút")
        val initial = CanvasUiState(opened.state)
        gate.initialize(opened.id, initial) {
            currentId = opened.id
            ui = initial
        }
    }

    private fun publishSwitch(opened: OpenedProject) {
        opened.note?.let { Log.i(TAG, it) }
        Log.i(TAG, "mở dự án ${opened.id}: ${opened.state.log.size} sự kiện, ${opened.state.document.allNodes().size} nút")
        val next = CanvasUiState(opened.state)
        gate.finishSwitch(opened.id, next) {
            currentId = opened.id
            ui = next
        }
    }
}
