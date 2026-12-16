package dev.bosz.ceilingcanvas.canvas

import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.focus.FocusRequester
import androidx.compose.ui.focus.focusRequester
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.semantics
import dev.bosz.ceilingcanvas.storage.ProjectSummary

/** Danh sách dự án: mở, tạo mới, đổi tên, xóa (có xác nhận). */
@Composable
fun ProjectsDialog(onDismiss: () -> Unit) {
    val list = ProjectSession.projects
    val currentId = ProjectSession.currentId
    var renaming by remember { mutableStateOf<ProjectSummary?>(null) }
    var deleting by remember { mutableStateOf<ProjectSummary?>(null) }
    LaunchedEffect(Unit) { ProjectSession.refreshProjects() }
    AlertDialog(
        onDismissRequest = onDismiss,
        title = { Text("Dự án") },
        text = {
            LazyColumn {
                items(list, key = { it.id }) { p ->
                    Row(modifier = Modifier.fillMaxWidth(), verticalAlignment = Alignment.CenterVertically) {
                        TextButton(
                            onClick = {
                                ProjectSession.openProject(p.id)
                                onDismiss()
                            },
                            enabled = p.id != currentId,
                            modifier = Modifier.weight(1f),
                        ) { Text(p.name) }
                        TextButton(
                            onClick = { renaming = p },
                            modifier = Modifier.semantics { contentDescription = "Đổi tên ${p.name}" },
                        ) { Text("Đổi tên") }
                        TextButton(
                            onClick = { deleting = p },
                            modifier = Modifier.semantics { contentDescription = "Xóa ${p.name}" },
                        ) { Text("Xóa") }
                    }
                }
            }
        },
        confirmButton = {
            TextButton(onClick = {
                ProjectSession.createProject()
                onDismiss()
            }) { Text("Dự án mới") }
        },
        dismissButton = { TextButton(onClick = onDismiss) { Text("Đóng") } },
    )
    val r = renaming
    if (r != null) RenameDialog(r, onDone = { renaming = null })
    val d = deleting
    if (d != null) DeleteDialog(d, onDone = { deleting = null })
}

@Composable
private fun RenameDialog(p: ProjectSummary, onDone: () -> Unit) {
    var text by remember { mutableStateOf(p.name) }
    val focus = remember { FocusRequester() }
    LaunchedEffect(Unit) {
        try {
            focus.requestFocus()
        } catch (e: IllegalStateException) {
            // Ô nhập chưa gắn vào cây giao diện: người dùng chạm vào ô để nhập.
        }
    }
    AlertDialog(
        onDismissRequest = onDone,
        title = { Text("Đổi tên dự án") },
        text = {
            OutlinedTextField(
                value = text,
                onValueChange = { text = it },
                singleLine = true,
                modifier = Modifier.focusRequester(focus),
            )
        },
        confirmButton = {
            TextButton(
                onClick = {
                    ProjectSession.renameProject(p.id, text)
                    onDone()
                },
                enabled = text.isNotBlank(),
            ) { Text("Lưu") }
        },
        dismissButton = { TextButton(onClick = onDone) { Text("Hủy") } },
    )
}

@Composable
private fun DeleteDialog(p: ProjectSummary, onDone: () -> Unit) {
    AlertDialog(
        onDismissRequest = onDone,
        title = { Text("Xóa dự án?") },
        text = { Text("Xóa \"${p.name}\" vĩnh viễn?") },
        confirmButton = {
            TextButton(onClick = {
                ProjectSession.deleteProject(p.id)
                onDone()
            }) { Text("Xác nhận xóa") }
        },
        dismissButton = { TextButton(onClick = onDone) { Text("Hủy") } },
    )
}
