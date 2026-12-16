package dev.bosz.ceilingcanvas.storage

import dev.bosz.ceilingcanvas.commands.EditorState
import dev.bosz.ceilingcanvas.model.Document
import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.sync.Mutex
import kotlinx.coroutines.sync.withLock
import kotlinx.coroutines.withTimeoutOrNull

data class DeleteResult(val deleted: Boolean, val replacement: OpenedProject?)

/**
 * Quản lý danh sách dự án và dự án đang mở: mở, tạo, đổi tên, xóa.
 * Chuyển dự án luôn chờ lưu xong dự án cũ; mở lỗi thì giữ nguyên dự án đang mở (và tự lưu của nó).
 * Xóa dự án đang mở thì chuyển sang dự án mới nhất còn mở được, hết thì tạo dự án mẫu.
 */
class ProjectManager(
    private val repository: ProjectRepository,
    private val demo: () -> Document,
    private val quietMs: Long = AutosaveCoordinator.DEFAULT_QUIET_MS,
    private val onProblem: (String) -> Unit = {},
    private val threshold: Int = ProjectRepository.DEFAULT_COMPACT_THRESHOLD,
) {
    private val mutex = Mutex()

    @Volatile
    private var coordinator: AutosaveCoordinator? = null

    @Volatile
    var currentId: String? = null
        private set

    suspend fun start(): OpenedProject = mutex.withLock {
        check(coordinator == null) { "ProjectManager đã start" }
        val opened = ProjectOpener.openOrCreate(repository, demo, threshold)
        attach(opened)
        opened
    }

    /** Không chặn: chuyển trạng thái mới cho tự lưu của dự án đang mở. */
    fun submit(state: EditorState) {
        coordinator?.submit(state)
    }

    /** Không chặn: yêu cầu nối nốt và chụp ảnh ngay (dùng ở onStop). */
    fun flush() {
        coordinator?.flush()
    }

    suspend fun flushAndWait() {
        mutex.withLock { flushCurrent() }
    }

    suspend fun list(): List<ProjectSummary> = repository.summaries()

    /** Trả null nếu đã là dự án đang mở hoặc không mở được (lý do báo qua onProblem, dự án đang mở giữ nguyên). */
    suspend fun open(id: String): OpenedProject? = mutex.withLock {
        if (id == currentId) return@withLock null
        flushCurrent()
        val notes = mutableListOf<String>()
        val opened = ProjectOpener.openExisting(repository, id, threshold, notes)
        if (opened == null) {
            for (n in notes) onProblem(n)
            return@withLock null
        }
        attach(opened)
        opened
    }

    suspend fun create(name: String? = null): OpenedProject = mutex.withLock {
        flushCurrent()
        val document = demo()
        val count = repository.summaries().size
        val clean = name?.trim()
        val projectName = if (clean.isNullOrEmpty()) "Dự án ${count + 1}" else clean
        val id = repository.create(projectName, document)
        val opened = OpenedProject(id, EditorState(document), null)
        attach(opened)
        opened
    }

    suspend fun rename(id: String, name: String): Boolean = mutex.withLock {
        val clean = name.trim()
        if (clean.isEmpty()) return@withLock false
        repository.rename(id, clean)
    }

    suspend fun delete(id: String): DeleteResult = mutex.withLock {
        val removed = try {
            repository.delete(id)
        } catch (e: CancellationException) {
            throw e
        } catch (e: Exception) {
            onProblem("Không xóa được $id: ${e.message}")
            return@withLock DeleteResult(false, null)
        }
        if (id != currentId) return@withLock DeleteResult(removed, null)
        coordinator?.close()
        coordinator = null
        currentId = null
        val replacement = ProjectOpener.openOrCreate(repository, demo, threshold)
        attach(replacement)
        DeleteResult(removed, replacement)
    }

    fun close() {
        coordinator?.close()
        coordinator = null
        currentId = null
    }

    private fun attach(opened: OpenedProject) {
        coordinator?.close()
        coordinator = AutosaveCoordinator.create(repository, opened.id, opened.state, quietMs, onProblem)
        currentId = opened.id
    }

    private suspend fun flushCurrent() {
        val c = coordinator ?: return
        val done = withTimeoutOrNull(FLUSH_TIMEOUT_MS) {
            c.flushAndAwait()
            true
        }
        if (done == null) onProblem("Hết thời gian chờ lưu dự án $currentId")
    }

    companion object {
        private const val FLUSH_TIMEOUT_MS = 10_000L
    }
}
