shopt -s expand_aliases
unset BASH_ENV
if [ -n "${WW_LIVE_ENV:-}" ] && [ -r "$WW_LIVE_ENV" ]; then
	source "$WW_LIVE_ENV"
else
	if [ -f "/data/data/com.termux/files/home/WWW/config/dump/aliases" ]; then source "/data/data/com.termux/files/home/WWW/config/dump/aliases"; elif [ -f "$HOME/.bash_aliases" ]; then source "$HOME/.bash_aliases"; fi
	if [ -f "/data/data/com.termux/files/home/WWW/config/dump/functions" ]; then source "/data/data/com.termux/files/home/WWW/config/dump/functions"; elif [ -f "$HOME/.bash_functions" ]; then source "$HOME/.bash_functions"; fi
fi
ẃ() { WW_ROOT="/data/data/com.termux/files/home/WWW" command "/data/data/com.termux/files/home/WWW/bin/ww-bin" "$@"; }
termux-clipboard-get() {
	if [ -n "${WW_FAKE_CLIP:-}" ] && [ -f "$WW_FAKE_CLIP" ]; then
		cat "$WW_FAKE_CLIP"
	else
		command termux-clipboard-get "$@"
	fi
}
termux-clipboard-set() {
	if [ -n "${WW_FAKE_CLIP:-}" ]; then
		cat > "$WW_FAKE_CLIP"
	else
		command termux-clipboard-set "$@"
	fi
}
# Xtrace (default OFF, WW_XTRACE=1 on)
if [ "${WW_XTRACE:-0}" = "1" ]; then
  exec 10>"$WW_XTRACE_LOG" 2>/dev/null
  export BASH_XTRACEFD=10
  export PS4='__WWXT__ L${LINENO}: '
  set -x
fi
# DEBUG trap (default ON, WW_DEBUG_TRAP=0 off)
if [ "${WW_DEBUG_TRAP:-1}" != "0" ]; then
  __ww_trap() { if [ -n "${__WW_IN_TRAP:-}" ]; then return; fi; __WW_IN_TRAP=1; printf '%s\n' "$BASH_COMMAND" >> "$WW_TRAP_LOG"; unset __WW_IN_TRAP; }
  trap '__ww_trap' DEBUG
fi
# __WW_CONTENT_START__

#!/data/data/com.termux/files/usr/bin/bash
set -Eeuo pipefail

# ==================== SETUP ====================
SESSION="20261227-CTRLUI-SHELL-NAV-01"
CLOUD_BASELINE="badede857c7529f1aa9b1895e95362a9fa4face1"

REAL_HOME="$HOME"
GIT_ROOT="$(realpath -e "$REAL_HOME/ten-reepo")"
SOURCE_ROOT="$(realpath -e "$GIT_ROOT/ctrlui")"
ANCHOR="$SOURCE_ROOT/Sổ neo đặc tả.md"
PROGRESS="$SOURCE_ROOT/Progress.md"
BUILD_SCRIPT="$SOURCE_ROOT/build.sh"
HISTORY_DIR="$SOURCE_ROOT/artifacts/command-history"

TMP_ROOT="$REAL_HOME/None/tmp/ctrlui/$SESSION"
LOG_DIR="$TMP_ROOT/logs"
TOOLCHAIN_DIR="$TMP_ROOT/toolchain"
BUILD_HOME="$TMP_ROOT/build-home"
BACKUP_DIR="$REAL_HOME/None/backup/ctrlui/$SESSION"

SDK_ROOT="$REAL_HOME/android-sdk"
JAVA_HOME="$PREFIX/lib/jvm/java-21-openjdk"
GRADLE_USER_HOME="$REAL_HOME/.gradle"
BUILD_TOOLS_VERSION="37.0.0"
PLATFORM_API="37.2"

mkdir -p "$TMP_ROOT" "$LOG_DIR" "$TOOLCHAIN_DIR" "$BUILD_HOME"

printf 'SETUP | SESSION=%s\n' "$SESSION"
printf 'SETUP | CLOUD_BASELINE=%s\n' "$CLOUD_BASELINE"
printf 'SETUP | GIT_ROOT=%s\n' "$GIT_ROOT"
printf 'SETUP | SOURCE_ROOT=%s\n' "$SOURCE_ROOT"
printf 'SETUP | LOCAL_HEAD=%s\n' "$(git -C "$GIT_ROOT" rev-parse HEAD)"

# Chỉ bổ sung các gói Termux cần thiết khi lệnh tương ứng chưa có.
declare -A PACKAGE_FOR=(
  [realpath]=coreutils
  [sha256sum]=coreutils
  [timeout]=coreutils
  [tee]=coreutils
  [stat]=coreutils
  [find]=findutils
  [file]=file
  [grep]=grep
  [sed]=sed
  [awk]=gawk
  [unzip]=unzip
  [zipinfo]=unzip
  [curl]=curl
  [python3]=python
  [git]=git
  [java]=openjdk-21
  [jarsigner]=openjdk-21
  [keytool]=openjdk-21
)

MISSING_PACKAGES=()
for tool in "${!PACKAGE_FOR[@]}"; do
  if ! command -v "$tool" >/dev/null 2>&1; then
    package="${PACKAGE_FOR[$tool]}"
    found=0
    for existing in "${MISSING_PACKAGES[@]}"; do
      [[ "$existing" == "$package" ]] && found=1
    done
    [[ "$found" == "1" ]] || MISSING_PACKAGES+=("$package")
  fi
done

if ((${#MISSING_PACKAGES[@]})); then
  printf 'SETUP | INSTALL_PACKAGES=%s\n' "${MISSING_PACKAGES[*]}"
  pkg install -y "${MISSING_PACKAGES[@]}"
else
  printf 'SETUP | TERMUX_TOOLS=AVAILABLE\n'
fi

# Java 21 đúng baseline.
if [[ ! -x "$JAVA_HOME/bin/java" ]]; then
  pkg install -y openjdk-21
fi

# Gradle 9.9.4: ưu tiên cache hiện có, nếu thiếu tải distribution chính thức
# và xác minh SHA-256 trước khi giải nén vào vùng tmp riêng của session.
GRADLE_BIN=""
WRAPPER_CACHE="$GRADLE_USER_HOME/wrapper/dists/gradle-9.9.4-bin"

if [[ -d "$WRAPPER_CACHE" ]]; then
  GRADLE_BIN="$(find "$WRAPPER_CACHE" -type f -path '*/bin/gradle' -perm -u+x 2>/dev/null | head -n 1 || true)"
fi

if [[ -z "$GRADLE_BIN" ]]; then
  SYSTEM_GRADLE="$(command -v gradle || true)"
  if [[ -n "$SYSTEM_GRADLE" ]]; then
    SYSTEM_VERSION="$("$SYSTEM_GRADLE" --version 2>&1 | sed -n 's/^Gradle //p' | head -n 1)"
    [[ "$SYSTEM_VERSION" == "9.9.4" ]] && GRADLE_BIN="$SYSTEM_GRADLE"
  fi
fi

if [[ -z "$GRADLE_BIN" ]]; then
  DIST_URL="https://services.gradle.org/distributions/gradle-9.9.4-bin.zip"
  DIST_ZIP="$TOOLCHAIN_DIR/gradle-9.9.4-bin.zip"
  DIST_SHA="$DIST_ZIP.sha256"

  printf 'SETUP | GRADLE_DOWNLOAD=%s\n' "$DIST_URL"
  curl -fL --retry 2 "$DIST_URL" -o "$DIST_ZIP"
  curl -fL --retry 2 "$DIST_URL.sha256" -o "$DIST_SHA"

  EXPECTED_SHA="$(awk '{print $1}' "$DIST_SHA" | head -n 1)"
  ACTUAL_SHA="$(sha256sum "$DIST_ZIP" | awk '{print $1}')"

  if [[ -z "$EXPECTED_SHA" || "$EXPECTED_SHA" != "$ACTUAL_SHA" ]]; then
    printf 'SETUP | GRADLE_SHA256=FAIL\n'
    exit 1
  fi

  unzip -q "$DIST_ZIP" -d "$TOOLCHAIN_DIR"
  GRADLE_BIN="$TOOLCHAIN_DIR/gradle-9.9.4/bin/gradle"
fi

GRADLE_VERSION="$("$GRADLE_BIN" --version 2>&1 | sed -n 's/^Gradle //p' | head -n 1)"
[[ "$GRADLE_VERSION" == "9.9.4" ]]

# Android SDK: cài đúng platform/build-tools nếu thiếu và SDK Manager tồn tại.
SDKMANAGER="$SDK_ROOT/cmdline-tools/latest/bin/sdkmanager"
if [[ ! -x "$SDKMANAGER" ]]; then
  SDKMANAGER="$(command -v sdkmanager || true)"
fi

SDK_READY=1
if [[ ! -f "$SDK_ROOT/platforms/android-$PLATFORM_API/android.jar" ||
      ! -x "$SDK_ROOT/build-tools/$BUILD_TOOLS_VERSION/aapt2" ||
      ! -x "$SDK_ROOT/build-tools/$BUILD_TOOLS_VERSION/aapt" ||
      ! -x "$SDK_ROOT/build-tools/$BUILD_TOOLS_VERSION/aidl" ||
      ! -x "$SDK_ROOT/build-tools/$BUILD_TOOLS_VERSION/zipalign" ]]; then

  if [[ -n "$SDKMANAGER" && -x "$SDKMANAGER" ]]; then
    export JAVA_HOME
    export ANDROID_HOME="$SDK_ROOT"
    export ANDROID_SDK_ROOT="$SDK_ROOT"

    set +o pipefail
    yes | "$SDKMANAGER" --sdk_root="$SDK_ROOT" --licenses \
      > "$LOG_DIR/sdk-licenses.log" 2>&1
    set -o pipefail

    "$SDKMANAGER" --sdk_root="$SDK_ROOT" --install \
      "platforms;android-$PLATFORM_API" \
      "build-tools;$BUILD_TOOLS_VERSION" \
      > "$LOG_DIR/sdk-install.log" 2>&1
  else
    SDK_READY=0
    printf 'SETUP | SDK_COMPONENTS=MISSING_NO_SDKMANAGER\n'
  fi
fi

BUILD_READY=1
[[ -x "$JAVA_HOME/bin/java" ]] || BUILD_READY=0
[[ -x "$GRADLE_BIN" ]] || BUILD_READY=0
[[ -f "$SDK_ROOT/platforms/android-$PLATFORM_API/android.jar" ]] || BUILD_READY=0
[[ -x "$SDK_ROOT/build-tools/$BUILD_TOOLS_VERSION/aapt2" ]] || BUILD_READY=0
[[ -x "$SDK_ROOT/build-tools/$BUILD_TOOLS_VERSION/aapt" ]] || BUILD_READY=0
[[ -x "$SDK_ROOT/build-tools/$BUILD_TOOLS_VERSION/aidl" ]] || BUILD_READY=0
[[ -x "$SDK_ROOT/build-tools/$BUILD_TOOLS_VERSION/zipalign" ]] || BUILD_READY=0
[[ "$SDK_READY" == "1" ]] || BUILD_READY=0

printf 'SETUP | JAVA_HOME=%s\n' "$JAVA_HOME"
printf 'SETUP | GRADLE=%s (%s)\n' "$GRADLE_BIN" "$GRADLE_VERSION"
printf 'SETUP | SDK=%s\n' "$SDK_ROOT"
printf 'SETUP | BUILD_TOOLS=%s\n' "$BUILD_TOOLS_VERSION"
printf 'SETUP | PLATFORM=android-%s\n' "$PLATFORM_API"
printf 'SETUP | BUILD_READY=%s\n' "$BUILD_READY"

for path in "$ANCHOR" "$PROGRESS" "$BUILD_SCRIPT"; do
  [[ -f "$path" && ! -L "$path" ]]
done

# ==================== MUTATE ====================
for path in \
  "$REAL_HOME/None" \
  "$REAL_HOME/None/backup" \
  "$REAL_HOME/None/backup/ctrlui" \
  "$BACKUP_DIR" \
  "$REAL_HOME/None/tmp" \
  "$REAL_HOME/None/tmp/ctrlui" \
  "$TMP_ROOT" \
  "$LOG_DIR" \
  "$HISTORY_DIR"; do
  [[ ! -L "$path" ]] || {
    printf 'MUTATE | REFUSE_SYMLINK=%s\n' "$path"
    exit 1
  }
  mkdir -p "$path"
done

chmod 700 "$BACKUP_DIR" "$TMP_ROOT" "$LOG_DIR" "$BUILD_HOME"

cp -p "$ANCHOR" "$BACKUP_DIR/Sổ neo đặc tả.md.before"
cp -p "$PROGRESS" "$BACKUP_DIR/Progress.md.before"

write_atomic() {
  local target="$1"
  local parent candidate
  parent="$(dirname "$target")"
  mkdir -p "$parent"
  candidate="$(mktemp "$parent/.atomic.XXXXXX")"

  if cat > "$candidate"; then
    if [[ -e "$target" ]]; then
      chmod --reference="$target" "$candidate" 2>/dev/null || true
    else
      chmod 600 "$candidate"
    fi
    mv -f "$candidate" "$target"
  else
    rm -f "$candidate"
    return 1
  fi
}

# Bảo toàn mọi file đích đã tồn tại tại Local trước khi thay nội dung.
TARGET_FILES=(
  "settings.gradle.kts"
  "build.gradle.kts"
  "gradle.properties"
  "app/build.gradle.kts"
  "app/proguard-rules.pro"
  "app/src/main/AndroidManifest.xml"
  "app/src/main/java/dev/bosz/ctrlui/app/MainActivity.kt"
  "app/src/main/java/dev/bosz/ctrlui/app/CtrlUiApp.kt"
  "app/src/main/java/dev/bosz/ctrlui/app/AppGraph.kt"
  "app/src/main/java/dev/bosz/ctrlui/app/navigation/Destination.kt"
  "app/src/main/java/dev/bosz/ctrlui/app/navigation/NavigationState.kt"
  "app/src/main/java/dev/bosz/ctrlui/app/navigation/NavigationHost.kt"
  "app/src/main/java/dev/bosz/ctrlui/designsystem/theme/CtrlUiTheme.kt"
  "app/src/main/java/dev/bosz/ctrlui/designsystem/components/FeatureActionCard.kt"
  "app/src/main/java/dev/bosz/ctrlui/features/shell/AppShellScreen.kt"
  "app/src/main/java/dev/bosz/ctrlui/features/shell/LiveTypeSelectionScreen.kt"
  "app/src/main/java/dev/bosz/ctrlui/features/shell/FeaturePlaceholderScreen.kt"
  "app/src/test/java/dev/bosz/ctrlui/app/navigation/NavigationStateTest.kt"
)

for rel in "${TARGET_FILES[@]}"; do
  target="$SOURCE_ROOT/$rel"
  if [[ -L "$target" ]]; then
    printf 'MUTATE | REFUSE_SYMLINK=%s\n' "$target"
    exit 1
  fi
  if [[ -f "$target" ]]; then
    mkdir -p "$BACKUP_DIR/source-before/$(dirname "$rel")"
    cp -p "$target" "$BACKUP_DIR/source-before/$rel"
  fi
done

# ---------- Gradle project ----------
write_atomic "$SOURCE_ROOT/settings.gradle.kts" <<'EOF'
pluginManagement {
    repositories {
        google()
        mavenCentral()
        gradlePluginPortal()
    }
}

dependencyResolutionManagement {
    repositoriesMode.set(RepositoriesMode.FAIL_ON_PROJECT_REPOS)
    repositories {
        google()
        mavenCentral()
    }
}

rootProject.name = "CtrlUi"
include(":app")
EOF

write_atomic "$SOURCE_ROOT/build.gradle.kts" <<'EOF'
plugins {
    id("com.android.application") version "9.6.0-rc01" apply false
    id("org.jetbrains.kotlin.plugin.compose") version "2.5.0" apply false
}
EOF

write_atomic "$SOURCE_ROOT/gradle.properties" <<'EOF'
org.gradle.jvmargs=-Xmx2g -Dfile.encoding=UTF-8
org.gradle.parallel=true
org.gradle.caching=true
android.useAndroidX=true
kotlin.code.style=official
EOF

write_atomic "$SOURCE_ROOT/app/build.gradle.kts" <<'EOF'
import org.jetbrains.kotlin.gradle.dsl.JvmTarget

plugins {
    id("com.android.application")
    id("org.jetbrains.kotlin.plugin.compose")
}

android {
    namespace = "dev.bosz.ctrlui"
    compileSdk = 37
    compileSdkMinor = 1

    defaultConfig {
        applicationId = "dev.bosz.ctrlui"
        minSdk = 26
        targetSdk = 37
        versionCode = 1
        versionName = "0.1.0-dev"
        testInstrumentationRunner = "androidx.test.runner.AndroidJUnitRunner"
    }

    buildFeatures {
        compose = true
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    testOptions {
        unitTests.isReturnDefaultValues = true
    }
}

kotlin {
    compilerOptions {
        jvmTarget.set(JvmTarget.JVM_17)
    }
}

dependencies {
    implementation(platform("androidx.compose:compose-bom:2026.12.00"))
    implementation("androidx.activity:activity-compose:1.13.0")
    implementation("androidx.compose.ui:ui")
    implementation("androidx.compose.ui:ui-tooling-preview")
    implementation("androidx.compose.material3:material3")

    debugImplementation("androidx.compose.ui:ui-tooling")
    testImplementation("junit:junit:4.13.2")
}
EOF

write_atomic "$SOURCE_ROOT/app/proguard-rules.pro" <<'EOF'
-keepattributes *Annotation*,Signature,InnerClasses,EnclosingMethod
EOF

# ---------- Android entry ----------
write_atomic "$SOURCE_ROOT/app/src/main/AndroidManifest.xml" <<'EOF'
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <application
        android:name=".app.CtrlUiApplication"
        android:allowBackup="false"
        android:label="CtrlUi"
        android:supportsRtl="true"
        android:theme="@android:style/Theme.Material.NoActionBar">
        <activity
            android:name=".app.MainActivity"
            android:exported="true">
            <intent-filter>
                <action android:name="android.intent.action.MAIN" />
                <category android:name="android.intent.category.LAUNCHER" />
            </intent-filter>
        </activity>
    </application>
</manifest>
EOF

write_atomic "$SOURCE_ROOT/app/src/main/java/dev/bosz/ctrlui/app/AppGraph.kt" <<'EOF'
package dev.bosz.ctrlui.app

data class AppGraph(
    val versionName: String,
    val localOnly: Boolean
) {
    companion object {
        fun create(): AppGraph = AppGraph(
            versionName = "0.1.0-dev",
            localOnly = true
        )
    }
}
EOF

write_atomic "$SOURCE_ROOT/app/src/main/java/dev/bosz/ctrlui/app/CtrlUiApp.kt" <<'EOF'
package dev.bosz.ctrlui.app

import android.app.Application
import androidx.compose.runtime.Composable
import dev.bosz.ctrlui.app.navigation.NavigationHost
import dev.bosz.ctrlui.designsystem.theme.CtrlUiTheme

class CtrlUiApplication : Application() {
    lateinit var graph: AppGraph
        private set

    override fun onCreate() {
        super.onCreate()
        graph = AppGraph.create()
    }
}

@Composable
fun CtrlUiRoot(graph: AppGraph) {
    CtrlUiTheme {
        NavigationHost(graph = graph)
    }
}
EOF

write_atomic "$SOURCE_ROOT/app/src/main/java/dev/bosz/ctrlui/app/MainActivity.kt" <<'EOF'
package dev.bosz.ctrlui.app

import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent

class MainActivity : ComponentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)

        val graph = (application as CtrlUiApplication).graph
        setContent {
            CtrlUiRoot(graph = graph)
        }
    }
}
EOF

# ---------- Navigation model ----------
write_atomic "$SOURCE_ROOT/app/src/main/java/dev/bosz/ctrlui/app/navigation/Destination.kt" <<'EOF'
package dev.bosz.ctrlui.app.navigation

enum class Destination(
    val route: String,
    val title: String,
    val description: String
) {
    HOME(
        "home",
        "Trung tâm",
        "Không gian điều hướng chính của CtrlUi."
    ),
    BUILD(
        "build",
        "Xây dựng",
        "Phân tích và mô hình hóa một màn hình thành dữ liệu Node."
    ),
    FLOW(
        "flow",
        "Luồng",
        "Liên kết nhiều màn hình thành một quy trình liên tục."
    ),
    TEMPLATE(
        "template",
        "Mẫu",
        "Quản lý dữ liệu quy trình có thể tái sử dụng."
    ),
    SIMULATOR(
        "simulator",
        "Mô phỏng",
        "Kiểm thử quy trình trong môi trường ngoại tuyến."
    ),
    LIVE_TYPE(
        "live-type",
        "Mở Live",
        "Chọn loại phiên trước khi đi tiếp."
    ),
    LIVE_BUILD_SETUP(
        "live-build-setup",
        "Xây dựng Live",
        "Lối vào phiên Xây dựng trực tiếp."
    ),
    LIVE_FLOW_SETUP(
        "live-flow-setup",
        "Luồng Live",
        "Lối vào phiên Luồng trực tiếp."
    ),
    SETTINGS(
        "settings",
        "Cài đặt",
        "Thiết lập ứng dụng CtrlUi."
    );

    companion object {
        fun fromRoute(route: String): Destination =
            entries.firstOrNull { it.route == route } ?: HOME
    }
}
EOF

write_atomic "$SOURCE_ROOT/app/src/main/java/dev/bosz/ctrlui/app/navigation/NavigationState.kt" <<'EOF'
package dev.bosz.ctrlui.app.navigation

import androidx.compose.runtime.saveable.Saver
import androidx.compose.runtime.saveable.listSaver
import java.util.UUID

data class NavigationEntry(
    val id: String,
    val destination: Destination,
    val contextId: String
)

data class NavigationState(
    // Instances are retained separately from the active back stack.
    // Popping a route never deletes its feature instance or saved UI state.
    val instances: List<NavigationEntry>,
    val backStack: List<String>
) {
    val currentEntry: NavigationEntry
        get() {
            val activeId = backStack.lastOrNull()
            return instances.firstOrNull { it.id == activeId }
                ?: instances.first()
        }

    fun navigate(
        destination: Destination,
        contextId: String = DEFAULT_CONTEXT,
        newId: () -> String = { UUID.randomUUID().toString() }
    ): NavigationState {
        val normalizedContext = contextId.trim()
        require(normalizedContext.isNotEmpty()) {
            "contextId must not be blank"
        }

        val existing = instances.firstOrNull {
            it.destination == destination &&
                it.contextId == normalizedContext
        }

        val target = existing ?: NavigationEntry(
            id = newId(),
            destination = destination,
            contextId = normalizedContext
        )

        val nextInstances = if (existing == null) {
            instances + target
        } else {
            instances
        }

        val existingStackIndex = backStack.indexOf(target.id)
        val nextStack = if (existingStackIndex >= 0) {
            backStack.take(existingStackIndex + 1)
        } else {
            backStack + target.id
        }

        return copy(
            instances = nextInstances,
            backStack = nextStack
        )
    }

    fun back(): NavigationState {
        if (backStack.size <= 1) return this
        return copy(backStack = backStack.dropLast(1))
    }

    fun toSaveList(): List<String> = buildList {
        add("1")
        add(backStack.size.toString())
        addAll(backStack)
        add(instances.size.toString())
        instances.forEach { entry ->
            add(entry.id)
            add(entry.destination.name)
            add(entry.contextId)
        }
    }

    companion object {
        const val DEFAULT_CONTEXT = "default"

        fun initial(): NavigationState {
            val home = NavigationEntry(
                id = "root-home",
                destination = Destination.HOME,
                contextId = DEFAULT_CONTEXT
            )
            return NavigationState(
                instances = listOf(home),
                backStack = listOf(home.id)
            )
        }

        fun fromSaveList(values: List<String>): NavigationState {
            return try {
                require(values.size >= 3 && values[0] == "1")

                var index = 1
                val stackCount = values[index++].toInt()
                require(stackCount > 0)
                require(index + stackCount < values.size)

                val stack = values.subList(index, index + stackCount)
                index += stackCount

                val instanceCount = values[index++].toInt()
                require(instanceCount > 0)
                require(values.size == index + instanceCount * 3)

                val instances = buildList {
                    repeat(instanceCount) {
                        val id = values[index++]
                        val destination = Destination.valueOf(values[index++])
                        val contextId = values[index++]
                        require(id.isNotBlank() && contextId.isNotBlank())
                        add(NavigationEntry(id, destination, contextId))
                    }
                }

                val ids = instances.map { it.id }.toSet()
                require(ids.size == instances.size)
                require(stack.all { it in ids })

                NavigationState(instances, stack)
            } catch (_: Exception) {
                initial()
            }
        }
    }
}

val NavigationStateSaver: Saver<NavigationState, Any> =
    listSaver(
        save = { state -> state.toSaveList() },
        restore = { values -> NavigationState.fromSaveList(values) }
    )
EOF

write_atomic "$SOURCE_ROOT/app/src/main/java/dev/bosz/ctrlui/app/navigation/NavigationHost.kt" <<'EOF'
package dev.bosz.ctrlui.app.navigation

import androidx.activity.compose.BackHandler
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.saveable.rememberSaveableStateHolder
import androidx.compose.runtime.setValue
import dev.bosz.ctrlui.app.AppGraph
import dev.bosz.ctrlui.features.shell.AppShellScreen
import dev.bosz.ctrlui.features.shell.FeaturePlaceholderScreen
import dev.bosz.ctrlui.features.shell.LiveTypeSelectionScreen

@Composable
fun NavigationHost(graph: AppGraph) {
    var state by rememberSaveable(stateSaver = NavigationStateSaver) {
        mutableStateOf(NavigationState.initial())
    }
    val stateHolder = rememberSaveableStateHolder()

    BackHandler(enabled = state.backStack.size > 1) {
        state = state.back()
    }

    val activeEntry = state.currentEntry

    stateHolder.SaveableStateProvider(activeEntry.id) {
        when (activeEntry.destination) {
            Destination.HOME -> AppShellScreen(
                versionName = graph.versionName,
                onNavigate = { destination ->
                    state = state.navigate(destination)
                }
            )

            Destination.LIVE_TYPE -> LiveTypeSelectionScreen(
                onNavigate = { destination ->
                    state = state.navigate(destination)
                },
                onBack = {
                    state = state.back()
                }
            )

            else -> FeaturePlaceholderScreen(
                destination = activeEntry.destination,
                onBack = {
                    state = state.back()
                }
            )
        }
    }
}
EOF

# ---------- Design System ----------
write_atomic "$SOURCE_ROOT/app/src/main/java/dev/bosz/ctrlui/designsystem/theme/CtrlUiTheme.kt" <<'EOF'
package dev.bosz.ctrlui.designsystem.theme

import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.darkColorScheme
import androidx.compose.material3.Typography
import androidx.compose.runtime.Composable
import androidx.compose.ui.graphics.Color

private val CosmicColors = darkColorScheme(
    primary = Color(0xFF22C55E),
    onPrimary = Color(0xFF050608),
    secondary = Color(0xFF60A5FA),
    background = Color(0xFF050608),
    surface = Color(0xFF111720),
    surfaceVariant = Color(0xFF19212C),
    onBackground = Color(0xFFF8FAFC),
    onSurface = Color(0xFFF8FAFC),
    onSurfaceVariant = Color(0xFFA1AAB8),
    outline = Color(0xFF283342),
    error = Color(0xFFEF4444)
)

@Composable
fun CtrlUiTheme(content: @Composable () -> Unit) {
    MaterialTheme(
        colorScheme = CosmicColors,
        typography = Typography(),
        content = content
    )
}
EOF

write_atomic "$SOURCE_ROOT/app/src/main/java/dev/bosz/ctrlui/designsystem/components/FeatureActionCard.kt" <<'EOF'
package dev.bosz.ctrlui.designsystem.components

import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Card
import androidx.compose.material3.CardDefaults
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp

@Composable
fun FeatureActionCard(
    title: String,
    description: String,
    eyebrow: String,
    primary: Boolean = false,
    modifier: Modifier = Modifier,
    onClick: () -> Unit
) {
    val background = if (primary) {
        Color(0xFF192B25)
    } else {
        Color(0xFF111720)
    }

    Card(
        onClick = onClick,
        modifier = modifier.fillMaxWidth(),
        shape = RoundedCornerShape(22.dp),
        colors = CardDefaults.cardColors(containerColor = background)
    ) {
        Row(
            modifier = Modifier.padding(18.dp),
            verticalAlignment = Alignment.CenterVertically
        ) {
            Column(modifier = Modifier.weight(1f)) {
                Text(
                    text = eyebrow,
                    color = if (primary) Color(0xFF22C55E) else Color(0xFFA1AAB8),
                    fontSize = 10.sp,
                    fontWeight = FontWeight.SemiBold,
                    letterSpacing = 1.2.sp
                )
                Text(
                    text = title,
                    color = Color(0xFFF8FAFC),
                    style = MaterialTheme.typography.titleLarge,
                    fontWeight = FontWeight.SemiBold
                )
                Text(
                    text = description,
                    color = Color(0xFFA1AAB8),
                    style = MaterialTheme.typography.bodyMedium
                )
            }
            Spacer(Modifier.width(12.dp))
            Text(
                text = "↗",
                color = if (primary) Color(0xFF22C55E) else Color(0xFFA1AAB8),
                fontSize = 24.sp
            )
        }
    }
}
EOF

# ---------- App Shell ----------
write_atomic "$SOURCE_ROOT/app/src/main/java/dev/bosz/ctrlui/features/shell/AppShellScreen.kt" <<'EOF'
package dev.bosz.ctrlui.features.shell

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.Card
import androidx.compose.material3.CardDefaults
import androidx.compose.material3.DropdownMenu
import androidx.compose.material3.DropdownMenuItem
import androidx.compose.material3.IconButton
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import dev.bosz.ctrlui.app.navigation.Destination
import dev.bosz.ctrlui.designsystem.components.FeatureActionCard

@Composable
fun AppShellScreen(
    versionName: String,
    onNavigate: (Destination) -> Unit
) {
    var menuExpanded by remember { mutableStateOf(false) }

    Scaffold(
        containerColor = Color(0xFF050608),
        bottomBar = {
            Surface(color = Color(0xFF0A0D12)) {
                Row(
                    modifier = Modifier
                        .fillMaxWidth()
                        .padding(horizontal = 20.dp, vertical = 14.dp),
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    Text(
                        text = "●",
                        color = Color(0xFF22C55E),
                        fontSize = 10.sp
                    )
                    Spacer(Modifier.width(8.dp))
                    Text(
                        text = "Tại thiết bị · Ngoại tuyến",
                        color = Color(0xFFA1AAB8),
                        fontSize = 12.sp
                    )
                    Spacer(Modifier.weight(1f))
                    Text(
                        text = versionName,
                        color = Color(0xFF64748B),
                        fontSize = 11.sp
                    )
                }
            }
        }
    ) { innerPadding ->
        Column(
            modifier = Modifier
                .fillMaxSize()
                .padding(innerPadding)
                .verticalScroll(rememberScrollState())
                .padding(horizontal = 20.dp, vertical = 18.dp)
        ) {
            Row(
                modifier = Modifier.fillMaxWidth(),
                verticalAlignment = Alignment.CenterVertically
            ) {
                Column {
                    TextButton(onClick = { menuExpanded = true }) {
                        Text(
                            text = "☰",
                            color = Color(0xFFF8FAFC),
                            fontSize = 23.sp
                        )
                    }
                    DropdownMenu(
                        expanded = menuExpanded,
                        onDismissRequest = { menuExpanded = false }
                    ) {
                        listOf(
                            Destination.BUILD,
                            Destination.FLOW,
                            Destination.TEMPLATE,
                            Destination.SIMULATOR,
                            Destination.LIVE_TYPE,
                            Destination.SETTINGS
                        ).forEach { destination ->
                            DropdownMenuItem(
                                text = { Text(destination.title) },
                                onClick = {
                                    menuExpanded = false
                                    onNavigate(destination)
                                }
                            )
                        }
                    }
                }

                Spacer(Modifier.width(8.dp))

                Column {
                    Text(
                        text = "CTRLUI",
                        color = Color(0xFFF8FAFC),
                        fontSize = 17.sp,
                        fontWeight = FontWeight.Bold,
                        letterSpacing = 2.sp
                    )
                    Text(
                        text = "BỘ ĐIỀU KHIỂN GIAO DIỆN",
                        color = Color(0xFF64748B),
                        fontSize = 9.sp,
                        letterSpacing = 1.sp
                    )
                }

                Spacer(Modifier.weight(1f))

                IconButton(onClick = { onNavigate(Destination.SETTINGS) }) {
                    Text(
                        text = "⚙",
                        color = Color(0xFFA1AAB8),
                        fontSize = 21.sp
                    )
                }
            }

            Spacer(Modifier.height(34.dp))

            Text(
                text = "KHÔNG GIAN LÀM VIỆC",
                color = Color(0xFF22C55E),
                fontSize = 10.sp,
                fontWeight = FontWeight.SemiBold,
                letterSpacing = 1.7.sp
            )
            Spacer(Modifier.height(8.dp))
            Text(
                text = "Chọn điểm bắt đầu",
                color = Color(0xFFF8FAFC),
                fontSize = 29.sp,
                fontWeight = FontWeight.Bold
            )
            Spacer(Modifier.height(7.dp))
            Text(
                text = "Mọi công việc được xử lý và lưu trữ tại thiết bị.",
                color = Color(0xFFA1AAB8),
                fontSize = 13.sp
            )

            Spacer(Modifier.height(24.dp))

            FeatureActionCard(
                title = "Xây dựng",
                description = "Phân tích và mô hình hóa một màn hình.",
                eyebrow = "HÀNH ĐỘNG CHÍNH",
                primary = true,
                onClick = { onNavigate(Destination.BUILD) }
            )

            Spacer(Modifier.height(13.dp))

            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.spacedBy(12.dp)
            ) {
                FeatureActionCard(
                    title = "Luồng",
                    description = "Liên kết nhiều màn hình.",
                    eyebrow = "QUY TRÌNH",
                    modifier = Modifier.weight(1f),
                    onClick = { onNavigate(Destination.FLOW) }
                )
                FeatureActionCard(
                    title = "Mẫu",
                    description = "Dữ liệu có thể tái sử dụng.",
                    eyebrow = "LƯU TRỮ",
                    modifier = Modifier.weight(1f),
                    onClick = { onNavigate(Destination.TEMPLATE) }
                )
            }

            Spacer(Modifier.height(13.dp))

            FeatureActionCard(
                title = "Mô phỏng",
                description = "Kiểm thử quy trình trong môi trường ngoại tuyến.",
                eyebrow = "KIỂM THỬ",
                onClick = { onNavigate(Destination.SIMULATOR) }
            )

            Spacer(Modifier.height(22.dp))

            FeatureActionCard(
                title = "Mở Live",
                description = "Chọn Xây dựng Live hoặc Luồng Live trước khi tiếp tục.",
                eyebrow = "ĐIỀU KHIỂN TRỰC TIẾP",
                onClick = { onNavigate(Destination.LIVE_TYPE) }
            )

            Spacer(Modifier.height(18.dp))
        }
    }
}
EOF

write_atomic "$SOURCE_ROOT/app/src/main/java/dev/bosz/ctrlui/features/shell/LiveTypeSelectionScreen.kt" <<'EOF'
package dev.bosz.ctrlui.features.shell

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import dev.bosz.ctrlui.app.navigation.Destination
import dev.bosz.ctrlui.designsystem.components.FeatureActionCard

@Composable
fun LiveTypeSelectionScreen(
    onNavigate: (Destination) -> Unit,
    onBack: () -> Unit
) {
    Column(
        modifier = Modifier
            .fillMaxSize()
            .padding(22.dp),
        verticalArrangement = Arrangement.Top
    ) {
        TextButton(onClick = onBack) {
            Text("← Quay lại", color = Color(0xFFA1AAB8))
        }

        Spacer(Modifier.height(28.dp))

        Text(
            text = "MỞ LIVE",
            color = Color(0xFF22C55E),
            fontSize = 10.sp,
            fontWeight = FontWeight.SemiBold,
            letterSpacing = 1.5.sp
        )
        Spacer(Modifier.height(8.dp))
        Text(
            text = "Chọn loại phiên",
            color = Color(0xFFF8FAFC),
            fontSize = 28.sp,
            fontWeight = FontWeight.Bold
        )
        Spacer(Modifier.height(8.dp))
        Text(
            text = "Chọn đúng công việc trước khi mở môi trường trực tiếp.",
            color = Color(0xFFA1AAB8),
            fontSize = 13.sp
        )

        Spacer(Modifier.height(24.dp))

        FeatureActionCard(
            title = "Xây dựng Live",
            description = "Phân tích và chỉnh sửa một màn hình trên ứng dụng đích.",
            eyebrow = "MỘT MÀN HÌNH",
            onClick = { onNavigate(Destination.LIVE_BUILD_SETUP) }
        )

        Spacer(Modifier.height(14.dp))

        FeatureActionCard(
            title = "Luồng Live",
            description = "Thu thập và liên kết nhiều màn hình theo quy trình.",
            eyebrow = "NHIỀU MÀN HÌNH",
            onClick = { onNavigate(Destination.LIVE_FLOW_SETUP) }
        )
    }
}
EOF

write_atomic "$SOURCE_ROOT/app/src/main/java/dev/bosz/ctrlui/features/shell/FeaturePlaceholderScreen.kt" <<'EOF'
package dev.bosz.ctrlui.features.shell

import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Card
import androidx.compose.material3.CardDefaults
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import dev.bosz.ctrlui.app.navigation.Destination

@Composable
fun FeaturePlaceholderScreen(
    destination: Destination,
    onBack: () -> Unit
) {
    val isLiveSetup = destination == Destination.LIVE_BUILD_SETUP ||
        destination == Destination.LIVE_FLOW_SETUP

    Column(
        modifier = Modifier
            .fillMaxSize()
            .padding(22.dp)
    ) {
        TextButton(onClick = onBack) {
            Text("← Quay lại", color = Color(0xFFA1AAB8))
        }

        Spacer(Modifier.height(30.dp))

        Text(
            text = destination.title.uppercase(),
            color = Color(0xFF22C55E),
            fontSize = 10.sp,
            fontWeight = FontWeight.SemiBold,
            letterSpacing = 1.5.sp
        )
        Spacer(Modifier.height(8.dp))
        Text(
            text = destination.title,
            color = Color(0xFFF8FAFC),
            fontSize = 28.sp,
            fontWeight = FontWeight.Bold
        )
        Spacer(Modifier.height(8.dp))
        Text(
            text = destination.description,
            color = Color(0xFFA1AAB8),
            fontSize = 14.sp
        )

        Spacer(Modifier.height(24.dp))

        Card(
            shape = RoundedCornerShape(18.dp),
            colors = CardDefaults.cardColors(
                containerColor = Color(0xFF111720)
            )
        ) {
            Column(modifier = Modifier.padding(18.dp)) {
                Text(
                    text = if (isLiveSetup) {
                        "Chưa khởi chạy phiên thực thi"
                    } else {
                        "Đang chờ thiết kế tính năng"
                    },
                    color = Color(0xFFF8FAFC),
                    fontWeight = FontWeight.SemiBold
                )
                Spacer(Modifier.height(7.dp))
                Text(
                    text = if (isLiveSetup) {
                        "Đây mới là bước chọn loại phiên. Chưa có adapter, chưa có hành động trên ứng dụng đích và chưa có phiên Live nào được tạo."
                    } else {
                        "Màn hình này là điểm điều hướng tạm thời. Nghiệp vụ, dữ liệu và thao tác sẽ được thiết kế rồi triển khai riêng theo từng tính năng."
                    },
                    color = Color(0xFFA1AAB8),
                    fontSize = 13.sp
                )
            }
        }
    }
}
EOF

# ---------- Navigation regression tests ----------
write_atomic "$SOURCE_ROOT/app/src/test/java/dev/bosz/ctrlui/app/navigation/NavigationStateTest.kt" <<'EOF'
package dev.bosz.ctrlui.app.navigation

import org.junit.Assert.assertEquals
import org.junit.Assert.assertNotEquals
import org.junit.Assert.assertTrue
import org.junit.Test

class NavigationStateTest {
    @Test
    fun sameFeatureAndContextReuseTheSameInstance() {
        val first = NavigationState.initial().navigate(
            Destination.BUILD,
            newId = { "build-default" }
        )
        val withFlow = first.navigate(
            Destination.FLOW,
            newId = { "flow-default" }
        )
        val reopened = withFlow.navigate(Destination.BUILD)

        assertEquals("build-default", reopened.currentEntry.id)
        assertEquals(3, reopened.instances.size)
        assertEquals(
            listOf("root-home", "build-default"),
            reopened.backStack
        )
    }

    @Test
    fun differentContextsCreateIndependentInstances() {
        val first = NavigationState.initial().navigate(
            Destination.BUILD,
            contextId = "project-a",
            newId = { "build-a" }
        )
        val second = first.navigate(
            Destination.BUILD,
            contextId = "project-b",
            newId = { "build-b" }
        )

        val builds = second.instances.filter {
            it.destination == Destination.BUILD
        }

        assertEquals(2, builds.size)
        assertNotEquals(builds[0].id, builds[1].id)
    }

    @Test
    fun backDoesNotDeleteFeatureInstance() {
        val opened = NavigationState.initial().navigate(
            Destination.BUILD,
            newId = { "build-retained" }
        )

        val returned = opened.back()

        assertEquals(Destination.HOME, returned.currentEntry.destination)
        assertTrue(returned.instances.any { it.id == "build-retained" })

        val reopened = returned.navigate(Destination.BUILD)
        assertEquals("build-retained", reopened.currentEntry.id)
    }

    @Test
    fun savedNavigationStateCanBeRestored() {
        val state = NavigationState.initial()
            .navigate(Destination.BUILD, newId = { "build-saved" })
            .navigate(
                Destination.FLOW,
                contextId = "flow-context",
                newId = { "flow-saved" }
            )

        val restored = NavigationState.fromSaveList(state.toSaveList())

        assertEquals(state.backStack, restored.backStack)
        assertEquals(state.instances, restored.instances)
        assertEquals(state.currentEntry, restored.currentEntry)
    }
}
EOF

# ---------- Ghi bốn quyết định đã duyệt vào Sổ neo ----------
python3 - "$ANCHOR" "$SESSION" <<'PY'
from pathlib import Path
import os
import sys
import tempfile

path = Path(sys.argv[1])
session = sys.argv[2]
text = path.read_text(encoding="utf-8")
marker = f"## Quyết định chi tiết Navigation — {session}"

section = f"""
{marker}

- Trạng thái: APPROVED — bốn quyết định chi tiết được Bosz duyệt.
- Back Stack và instance:
  - Mặc định một instance cho mỗi cặp Feature + work context.
  - Mở lại cùng Feature/context phải tái sử dụng instance hiện có, không nhân bản.
  - Chỉ tạo instance khác khi context độc lập khác nhau; mỗi instance có định danh ổn định riêng.
  - Back Stack chỉ điều khiển thứ tự điều hướng; pop không tự xóa Feature State hoặc dữ liệu.
- Phân tầng Feature State:
  - RAM: dữ liệu tạm thời, có thể mất khi process kết thúc.
  - Saved State: dữ liệu UI nhỏ, có thể tuần tự hóa, dùng khôi phục giao diện/điều hướng.
  - Database: dữ liệu nghiệp vụ cần tồn tại bền vững.
  - Feature sở hữu state nghiệp vụ; Navigation không sở hữu hoặc tự ý xóa state đó.
- Rời khỏi Live:
  - Navigation không tự quyết định dừng, pause hay tiếp tục phiên.
  - Live Manager quyết định theo loại phiên, trạng thái runtime và capability thực tế của adapter.
  - Không xem phiên là ACTIVE/resumable chỉ vì màn hình hoặc Navigation State được khôi phục.
- Nhấn Back khi Live đang thực thi:
  - Phải xác định trạng thái runtime thật trước khi quyết định.
  - Có thể giữ người dùng ở phiên đang chạy, pause nếu adapter hỗ trợ, hoặc chỉ kết thúc sau xác nhận tường minh.
  - Không hiển thị hoặc báo Pause thành công nếu adapter không hỗ trợ hoặc thao tác thất bại.
- Process Death không tự động phát lại hành động thực thi. Khôi phục Navigation/UI không đồng nghĩa khôi phục phiên Live.
- Mọi Feature vẫn chịu cổng nghiệm thu năm tiêu chí tại mục 2.2: Thông minh, Chính xác, Mượt, Nhanh, Chất lượng. Chỉ PASS khi cả năm đều đạt; không bù trừ giữa các tiêu chí.
- Phạm vi triển khai đợt đầu: App Shell + Navigation nền. Chưa triển khai nghiệp vụ Build/Flow/Template/Simulator/Live.
- Cách tổ chức build tạm thời: một Gradle module `:app`, giữ ranh giới package theo kiến trúc; đồ thị module cuối cùng tiếp tục được quyết định theo dependency thực tế của các lát cắt tiếp theo.
- Session: `{session}`.

"""

if marker not in text:
    text = text.rstrip() + "\n\n" + section.lstrip()

def atomic_write(target: Path, content: str):
    fd, candidate = tempfile.mkstemp(
        prefix="." + target.name + ".atomic.",
        dir=str(target.parent)
    )
    try:
        with os.fdopen(fd, "w", encoding="utf-8", newline="") as stream:
            stream.write(content)
        os.chmod(candidate, target.stat().st_mode)
        os.replace(candidate, target)
    except Exception:
        try:
            os.unlink(candidate)
        except FileNotFoundError:
            pass
        raise

atomic_write(path, text)
print("MUTATE | ANCHOR_NAV_DECISIONS=RECORDED")
PY

# Lưu chính xác executable vào Cloud History.
HISTORY_SH="$HISTORY_DIR/$SESSION.sh"
HISTORY_MD="$HISTORY_DIR/$SESSION.md"
HISTORY_CANDIDATE="$(mktemp "$HISTORY_DIR/.${SESSION}.sh.XXXXXX")"
cp -p "${BASH_SOURCE[0]}" "$HISTORY_CANDIDATE"
chmod 700 "$HISTORY_CANDIDATE"
mv "$HISTORY_CANDIDATE" "$HISTORY_SH"

# ---------- Build và unit test ----------
TEST_RC=125
BUILD_RC=125

if [[ "$BUILD_READY" == "1" ]]; then
  export HOME="$BUILD_HOME"
  export GRADLE_USER_HOME
  export JAVA_HOME
  export ANDROID_HOME="$SDK_ROOT"
  export ANDROID_SDK_ROOT="$SDK_ROOT"
  export PATH="$JAVA_HOME/bin:$SDK_ROOT/build-tools/$BUILD_TOOLS_VERSION:$PATH"

  export LOCALFM_PROJ_DIR="$SOURCE_ROOT"
  export LOCALFM_SDK_ROOT="$SDK_ROOT"
  export LOCALFM_JAVA_HOME="$JAVA_HOME"
  export LOCALFM_GRADLE_BIN="$GRADLE_BIN"
  export LOCALFM_BUILD_TOOLS_VERSION="$BUILD_TOOLS_VERSION"
  export LOCALFM_PLATFORM_API="$PLATFORM_API"

  AAPT2_BIN="$SDK_ROOT/build-tools/$BUILD_TOOLS_VERSION/aapt2"

  set +e
  "$GRADLE_BIN" \
    -Pandroid.aapt2FromMavenOverride="$AAPT2_BIN" \
    :app:testDebugUnitTest \
    --no-daemon --console=plain \
    > "$LOG_DIR/unit-tests.log" 2>&1
  TEST_RC=$?
  set -e

  printf 'MUTATE | UNIT_TESTS_EXIT=%s\n' "$TEST_RC"

  set +e
  bash "$BUILD_SCRIPT" debug \
    > "$LOG_DIR/debug-build.log" 2>&1
  BUILD_RC=$?
  set -e

  printf 'MUTATE | DEBUG_BUILD_EXIT=%s\n' "$BUILD_RC"
else
  printf 'MUTATE | BUILD_SKIPPED=TOOLCHAIN_NOT_READY\n'
fi

export HOME="$REAL_HOME"

if [[ -s "$SOURCE_ROOT/app/build/outputs/apk/debug/app-debug.apk" ]]; then
  APK_PATH="$SOURCE_ROOT/app/build/outputs/apk/debug/app-debug.apk"
  APK_SIZE="$(du -h "$APK_PATH" | awk '{print $1}')"
else
  APK_PATH="NOT_CREATED"
  APK_SIZE="UNKNOWN"
fi

if [[ "$TEST_RC" == "0" && "$BUILD_RC" == "0" ]]; then
  SESSION_STATUS="SOURCE_AND_DEBUG_BUILD_PASS"
elif [[ "$BUILD_RC" == "0" ]]; then
  SESSION_STATUS="DEBUG_BUILD_PASS_TEST_FAIL"
elif [[ "$BUILD_RC" == "125" ]]; then
  SESSION_STATUS="SOURCE_WRITTEN_BUILD_BLOCKED"
else
  SESSION_STATUS="SOURCE_WRITTEN_BUILD_FAIL"
fi

# ---------- Cập nhật Progress bằng kết quả thực tế ----------
python3 - "$PROGRESS" "$HISTORY_MD" "$HISTORY_SH" \
  "$SESSION" "$SESSION_STATUS" "$TEST_RC" "$BUILD_RC" \
  "$APK_PATH" "$APK_SIZE" "$BUILD_READY" "$TMP_ROOT" "$BACKUP_DIR" <<'PY'
from pathlib import Path
import os
import sys
import tempfile

(
    progress_arg, history_md_arg, history_sh_arg,
    session, status, test_rc, build_rc,
    apk_path, apk_size, build_ready, tmp_root, backup_dir
) = sys.argv[1:]

progress_path = Path(progress_arg)
history_md = Path(history_md_arg)
history_sh = Path(history_sh_arg)

section = f"""
## Source đợt 01 — App Shell + Navigation — {session}

- Trạng thái: {status}.
- Phạm vi: App Shell Command Center, điều hướng, Back Stack, giữ instance và chọn loại Live.
- Bốn quyết định Navigation đã được ghi vào Sổ neo đặc tả.
- Cổng nghiệm thu từng Feature vẫn là đủ năm tiêu chí tại mục 2.2; Source được tạo không đồng nghĩa Feature đã PASS.
- Gradle module: `:app` tạm thời cho lát cắt đầu; ranh giới package được giữ để có thể tách module sau khi dependency graph được xác định.
- Unit test `:app:testDebugUnitTest`: exit {test_rc}.
- Local FM Debug build: exit {build_rc}.
- Debug APK: `{apk_path}`.
- Kích thước APK: `{apk_size}`.
- Toolchain sẵn sàng: `{build_ready}`.
- Log: `~/None/tmp/ctrlui/{session}/logs/`.
- Backup: `~/None/backup/ctrlui/{session}/`.
- Command history: `ctrlui/artifacts/command-history/{session}.md` và `{session}.sh`.
- Không sửa `ctrlui/build.sh`; không cài APK lên thiết bị.
- Không triển khai nghiệp vụ Build/Flow/Template/Simulator/Live trong lát cắt này.
- Bước tiếp theo: Bosz kiểm tra APK và giao diện thực tế; xử lý lỗi build/runtime nếu có, sau đó thiết kế screen contract của Build.

"""

current = progress_path.read_text(encoding="utf-8")
marker = f"## Source đợt 01 — App Shell + Navigation — {session}"
if marker not in current:
    current = current.rstrip() + "\n\n" + section.lstrip()

def atomic_write(path: Path, content: str):
    fd, candidate = tempfile.mkstemp(
        prefix="." + path.name + ".atomic.",
        dir=str(path.parent)
    )
    try:
        with os.fdopen(fd, "w", encoding="utf-8", newline="") as stream:
            stream.write(content)
        os.chmod(candidate, path.stat().st_mode if path.exists() else 0o600)
        os.replace(candidate, path)
    except Exception:
        try:
            os.unlink(candidate)
        except FileNotFoundError:
            pass
        raise

atomic_write(progress_path, current)

history = f"""# {session}

- Status: {status}.
- Cloud baseline at generation: `main` @ `badede857c7529f1aa9b1895e95362a9fa4face1`.
- Scope: first vertical slice — App Shell + Navigation.
- Approved Navigation decisions recorded in `ctrlui/Sổ neo đặc tả.md`.
- Source structure: single temporary `:app` Gradle module with package boundaries.
- Unit tests `:app:testDebugUnitTest`: exit {test_rc}.
- Local FM Debug build: exit {build_rc}.
- Debug APK: `{apk_path}`.
- APK size: `{apk_size}`.
- Toolchain ready: `{build_ready}`.
- Build logs: `~/None/tmp/ctrlui/{session}/logs/`.
- Backup: `~/None/backup/ctrlui/{session}/`.
- Progress updated from this command's actual exit codes.
- No APK installation, no Local FM build script mutation.
- Previous history files were not overwritten.

## Artifacts

- `{history_sh.relative_to(Path(progress_arg).parent.parent)}`
- `{history_md.relative_to(Path(progress_arg).parent.parent)}`

"""
atomic_write(history_md, history)
print("MUTATE | PROGRESS_UPDATED")
print("MUTATE | HISTORY_MD_CREATED")
PY

# ==================== REPORT ====================
printf '\nREPORT | SESSION=%s\n' "$SESSION"
printf 'REPORT | STATUS=%s\n' "$SESSION_STATUS"
printf 'REPORT | UNIT_TESTS_EXIT=%s\n' "$TEST_RC"
printf 'REPORT | DEBUG_BUILD_EXIT=%s\n' "$BUILD_RC"
printf 'REPORT | APK=%s\n' "$APK_PATH"
printf 'REPORT | APK_SIZE=%s\n' "$APK_SIZE"

printf '\nREPORT | BUILD LOG TAIL\n'
for log in "$LOG_DIR/unit-tests.log" "$LOG_DIR/debug-build.log"; do
  if [[ -f "$log" ]]; then
    printf '\n--- %s ---\n' "$log"
    tail -n 35 "$log"
  fi
done

printf '\nREPORT | TOUCHED SOURCE FILES\n'
for rel in "${TARGET_FILES[@]}"; do
  [[ -f "$SOURCE_ROOT/$rel" ]] && printf '%s\n' "$SOURCE_ROOT/$rel"
done
printf '%s\n' "$ANCHOR" "$PROGRESS" "$HISTORY_MD" "$HISTORY_SH"

printf '\nREPORT | BACKUP FILES\n'
find "$BACKUP_DIR" -type f -print

printf '\nREPORT | SHA-256\n'
sha256sum \
  "$ANCHOR" \
  "$PROGRESS" \
  "$HISTORY_MD" \
  "$HISTORY_SH"

printf '\nREPORT | git status -s && git diff HEAD --stat\n'
git -C "$GIT_ROOT" status -s
git -C "$GIT_ROOT" diff HEAD --stat

printf '\nREPORT | SESSION_COMPLETE=%s\n' "$SESSION_STATUS"

# Cleanup trace/trap
set +x 2>/dev/null || true
exec 10>&- 2>/dev/null || true
trap - DEBUG 2>/dev/null || true
