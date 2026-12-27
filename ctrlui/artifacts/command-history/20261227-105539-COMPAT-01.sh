#!/data/data/com.termux/files/usr/bin/bash
set -Eeuo pipefail

# ==================== Setup ====================
SESSION="${CTRLUI_SESSION:?Missing session}"
GIT_ROOT="$(realpath -e "$HOME/ten-reepo")"
SOURCE_ROOT="$GIT_ROOT/ctrlui"
PROGRESS="$SOURCE_ROOT/Progress.md"
BUILD_SCRIPT="$SOURCE_ROOT/build.sh"

TMP_ROOT="$HOME/None/tmp/ctrlui/$SESSION"
SRC="$TMP_ROOT/src"
LOG_DIR="$TMP_ROOT/logs"
TEMP_HOME="$TMP_ROOT/home"

BACKUP_DIR="$HOME/None/backup/ctrlui/$SESSION"
HISTORY_DIR="$SOURCE_ROOT/artifacts/command-history"

SDK_ROOT="$HOME/android-sdk"
JAVA_HOME="$PREFIX/lib/jvm/java-21-openjdk"
GRADLE_USER_HOME="$HOME/.gradle"
BUILD_TOOLS_VERSION="37.0.0"
PLATFORM_API="37.2"
PACKAGE_ID="dev.bosz.ctrlui.compat"

need() {
  command -v "$1" >/dev/null 2>&1 || {
    printf 'SETUP | MISSING_TOOL=%s\n' "$1"
    exit 1
  }
}

for t in realpath git bash date mkdir chmod mktemp cp mv rm \
         find sort grep sed awk head tail stat sha256sum file \
         java keytool timeout unzip zipinfo jarsigner tee python3; do
  need "$t"
done

[[ -d "$SOURCE_ROOT" && ! -L "$SOURCE_ROOT" ]]
[[ -f "$PROGRESS" && ! -L "$PROGRESS" ]]
[[ -f "$BUILD_SCRIPT" && ! -L "$BUILD_SCRIPT" ]]
[[ -d "$SDK_ROOT" ]]
[[ -x "$JAVA_HOME/bin/java" ]]
[[ -d "$SDK_ROOT/build-tools/$BUILD_TOOLS_VERSION" ]]
[[ -f "$SDK_ROOT/platforms/android-$PLATFORM_API/android.jar" ]]

# Chỉ dùng đúng Gradle 9.9.4; không tự tải hoặc cài.
GRADLE_BIN=""
WRAPPER_CACHE="$HOME/.gradle/wrapper/dists/gradle-9.9.4-bin"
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

[[ -n "$GRADLE_BIN" && -x "$GRADLE_BIN" ]] || {
  printf 'SETUP | REQUIRED_GRADLE=9.9.4 | FOUND=NOT_AVAILABLE\n'
  printf 'SETUP | STOP=No installation or download permitted\n'
  exit 1
}

GRADLE_VERSION="$("$GRADLE_BIN" --version 2>&1 | sed -n 's/^Gradle //p' | head -n 1)"
[[ "$GRADLE_VERSION" == "9.9.4" ]]

JAVA_VERSION="$("$JAVA_HOME/bin/java" -version 2>&1 | head -n 1)"
AAPT2_BIN="$SDK_ROOT/build-tools/$BUILD_TOOLS_VERSION/aapt2"

[[ -x "$AAPT2_BIN" ]]
[[ -x "$SDK_ROOT/build-tools/$BUILD_TOOLS_VERSION/aapt" ]]
[[ -x "$SDK_ROOT/build-tools/$BUILD_TOOLS_VERSION/aidl" ]]
[[ -x "$SDK_ROOT/build-tools/$BUILD_TOOLS_VERSION/zipalign" ]]

printf 'SETUP | SESSION=%s\n' "$SESSION"
printf 'SETUP | GIT_ROOT=%s\n' "$GIT_ROOT"
printf 'SETUP | SOURCE_ROOT=%s\n' "$SOURCE_ROOT"
printf 'SETUP | CLOUD_BASELINE=ca65d9d21c829fdcd7153bb74d66756168f92b4e\n'
printf 'SETUP | GRADLE=%s (%s)\n' "$GRADLE_BIN" "$GRADLE_VERSION"
printf 'SETUP | JAVA=%s (%s)\n' "$JAVA_HOME" "$JAVA_VERSION"
printf 'SETUP | SDK=%s\n' "$SDK_ROOT"
printf 'SETUP | BUILD_TOOLS=%s\n' "$BUILD_TOOLS_VERSION"
printf 'SETUP | PLATFORM=android-%s\n' "$PLATFORM_API"
printf 'SETUP | BUILD_SCRIPT=%s\n' "$BUILD_SCRIPT"
printf 'SETUP | TEMP_PROJECT=%s\n' "$SRC"

# ==================== Mutate ====================
for p in "$HOME/None/backup" "$HOME/None/backup/ctrlui" \
         "$BACKUP_DIR" "$HOME/None/tmp/ctrlui" "$TMP_ROOT" \
         "$SRC" "$LOG_DIR" "$TEMP_HOME" \
         "$SOURCE_ROOT/artifacts" "$HISTORY_DIR"; do
  [[ ! -L "$p" ]] || {
    printf 'MUTATE | REFUSE_SYMLINK=%s\n' "$p"
    exit 1
  }
  mkdir -p "$p"
done
chmod 700 "$TMP_ROOT" "$TEMP_HOME" "$BACKUP_DIR"

write_atomic() {
  local target="$1"
  local parent
  parent="$(dirname "$target")"
  local candidate
  candidate="$(mktemp "$parent/.atomic.XXXXXX")"
  if cat > "$candidate"; then
    chmod --reference="$target" "$candidate" 2>/dev/null || true
    mv -f "$candidate" "$target"
  else
    rm -f "$candidate"
    return 1
  fi
}

cp -p "$PROGRESS" "$BACKUP_DIR/Progress.md.before"

# Project settings: không dùng local.properties, không tạo trong Source root.
write_atomic "$SRC/settings.gradle.kts" <<'EOF'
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
rootProject.name = "CtrlUiCompatibility"
include(":app")
EOF

write_atomic "$SRC/build.gradle.kts" <<'EOF'
plugins {
    id("com.android.application") version "9.6.0" apply false
    id("org.jetbrains.kotlin.plugin.compose") version "2.5.0" apply false
    id("org.jetbrains.kotlin.plugin.serialization") version "2.5.0" apply false
    id("com.google.devtools.ksp") version "2.3.16" apply false
}
EOF

write_atomic "$SRC/gradle.properties" <<'EOF'
org.gradle.jvmargs=-Xmx3g -Dfile.encoding=UTF-8
org.gradle.parallel=true
org.gradle.caching=true
android.useAndroidX=true
kotlin.code.style=official
EOF

mkdir -p "$SRC/app/src/main/java/dev/bosz/ctrlui/compat"
mkdir -p "$SRC/app/schemas"

write_atomic "$SRC/app/build.gradle.kts" <<'EOF'
import org.jetbrains.kotlin.gradle.dsl.JvmTarget

plugins {
    id("com.android.application")
    id("org.jetbrains.kotlin.plugin.compose")
    id("org.jetbrains.kotlin.plugin.serialization")
    id("com.google.devtools.ksp")
}

android {
    namespace = "dev.bosz.ctrlui.compat"
    compileSdk = 37

    defaultConfig {
        applicationId = "dev.bosz.ctrlui.compat"
        minSdk = 26
        targetSdk = 37
        versionCode = 1
        versionName = "0.1-compat"
    }

    signingConfigs {
        create("compat") {
            storeFile = file(System.getenv("CTRLUI_TEST_KEYSTORE")
                ?: error("CTRLUI_TEST_KEYSTORE missing"))
            storePassword = System.getenv("CTRLUI_TEST_STORE_PASSWORD")
                ?: error("CTRLUI_TEST_STORE_PASSWORD missing")
            keyAlias = System.getenv("CTRLUI_TEST_KEY_ALIAS")
                ?: error("CTRLUI_TEST_KEY_ALIAS missing")
            keyPassword = System.getenv("CTRLUI_TEST_KEY_PASSWORD")
                ?: error("CTRLUI_TEST_KEY_PASSWORD missing")
        }
    }

    buildTypes {
        debug {
            applicationIdSuffix = ".debug"
        }
        release {
            signingConfig = signingConfigs.getByName("compat")
            isMinifyEnabled = true
            isShrinkResources = true
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro"
            )
        }
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    buildFeatures {
        compose = true
    }
}

kotlin {
    compilerOptions {
        jvmTarget.set(JvmTarget.JVM_17)
    }
}

ksp {
    arg("room.schemaLocation", "$projectDir/schemas")
}

dependencies {
    implementation(platform("androidx.compose:compose-bom:2026.12.00"))
    implementation("androidx.activity:activity-compose:1.13.0")
    implementation("androidx.compose.ui:ui")
    implementation("androidx.compose.ui:ui-tooling-preview")
    implementation("androidx.compose.material3:material3")

    implementation("androidx.core:core-ktx:1.19.1")
    implementation("androidx.lifecycle:lifecycle-runtime-compose:2.11.1")
    implementation("androidx.navigation3:navigation3-runtime:1.2.2")
    implementation("androidx.navigation3:navigation3-ui:1.2.2")

    implementation("androidx.room3:room-runtime:3.0.3")
    ksp("androidx.room3:room-compiler:3.0.3")

    implementation("androidx.datastore:datastore-preferences:1.3.0")
    implementation("androidx.work:work-runtime-ktx:2.12.0")

    implementation("org.jetbrains.kotlinx:kotlinx-coroutines-android:1.11.0")
    implementation("org.jetbrains.kotlinx:kotlinx-serialization-json:1.13.0")
}
EOF

write_atomic "$SRC/app/proguard-rules.pro" <<'EOF'
-keepattributes *Annotation*,Signature,InnerClasses,EnclosingMethod
-keep class **_Impl { *; }
-keep @androidx.room3.Entity class * { *; }
EOF

write_atomic "$SRC/app/src/main/AndroidManifest.xml" <<'EOF'
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <application
        android:allowBackup="false"
        android:label="CtrlUi Compatibility"
        android:theme="@android:style/Theme.Material.Light.NoActionBar">
        <activity
            android:name=".MainActivity"
            android:exported="true">
            <intent-filter>
                <action android:name="android.intent.action.MAIN" />
                <category android:name="android.intent.category.LAUNCHER" />
            </intent-filter>
        </activity>
    </application>
</manifest>
EOF

write_atomic "$SRC/app/src/main/java/dev/bosz/ctrlui/compat/MainActivity.kt" <<'EOF'
package dev.bosz.ctrlui.compat

import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.room3.Dao
import androidx.room3.Database
import androidx.room3.Entity
import androidx.room3.PrimaryKey
import androidx.room3.Query
import androidx.room3.RoomDatabase
import kotlinx.serialization.Serializable

@Entity(tableName = "compat_probe")
data class ProbeEntity(
    @PrimaryKey(autoGenerate = true) val id: Long = 0,
    val payload: String
)

@Dao
interface ProbeDao {
    @Query("SELECT * FROM compat_probe")
    suspend fun all(): List<ProbeEntity>
}

@Database(entities = [ProbeEntity::class], version = 1, exportSchema = true)
abstract class ProbeDatabase : RoomDatabase() {
    abstract fun probeDao(): ProbeDao
}

@Serializable
data class ProbePayload(
    val name: String,
    val revision: Int
)

class MainActivity : ComponentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setContent {
            MaterialTheme {
                Surface {
                    Text("CtrlUi compatibility stack")
                }
            }
        }
    }
}
EOF

# Keystore thử nghiệm riêng; không dùng keystore cá nhân.
export CTRLUI_TEST_KEYSTORE="$TMP_ROOT/compat-test.keystore"
export CTRLUI_TEST_STORE_PASSWORD="CtrlUiCompatStore2026"
export CTRLUI_TEST_KEY_ALIAS="ctrlui-compat"
export CTRLUI_TEST_KEY_PASSWORD="CtrlUiCompatKey2026"

"$JAVA_HOME/bin/keytool" -genkeypair -noprompt \
  -keystore "$CTRLUI_TEST_KEYSTORE" \
  -storepass "$CTRLUI_TEST_STORE_PASSWORD" \
  -keypass "$CTRLUI_TEST_KEY_PASSWORD" \
  -alias "$CTRLUI_TEST_KEY_ALIAS" \
  -dname "CN=CtrlUi Compatibility Test, OU=Local, O=CtrlUi, C=VN" \
  -keyalg RSA -keysize 2048 -validity 3650 \
  > "$LOG_DIR/keystore.log" 2>&1

export JAVA_HOME
export ANDROID_HOME="$SDK_ROOT"
export ANDROID_SDK_ROOT="$SDK_ROOT"
export GRADLE_USER_HOME
export PATH="$JAVA_HOME/bin:$SDK_ROOT/build-tools/$BUILD_TOOLS_VERSION:$PATH"

export LOCALFM_PROJ_DIR="$SRC"
export LOCALFM_SDK_ROOT="$SDK_ROOT"
export LOCALFM_JAVA_HOME="$JAVA_HOME"
export LOCALFM_GRADLE_BIN="$GRADLE_BIN"
export LOCALFM_BUILD_TOOLS_VERSION="$BUILD_TOOLS_VERSION"
export LOCALFM_PLATFORM_API="$PLATFORM_API"

run_stage() {
  local label="$1"
  shift
  local rc=0

  printf '\nMUTATE | STAGE_START=%s\n' "$label"
  set +e
  (
    export HOME="$TEMP_HOME"
    export GRADLE_USER_HOME
    export JAVA_HOME ANDROID_HOME ANDROID_SDK_ROOT PATH
    export LOCALFM_PROJ_DIR LOCALFM_SDK_ROOT LOCALFM_JAVA_HOME
    export LOCALFM_GRADLE_BIN LOCALFM_BUILD_TOOLS_VERSION LOCALFM_PLATFORM_API
    export CTRLUI_TEST_KEYSTORE CTRLUI_TEST_STORE_PASSWORD
    export CTRLUI_TEST_KEY_ALIAS CTRLUI_TEST_KEY_PASSWORD
    "$@"
  ) > "$LOG_DIR/$label.log" 2>&1
  rc=$?
  set -e

  printf '%s | EXIT=%s | LOG=%s\n' "$label" "$rc" "$LOG_DIR/$label.log"
  printf '%s=%s\n' "$label" "$rc" >> "$LOG_DIR/stage-results.txt"
  return 0
}

run_stage "toolchain-check" "$BUILD_SCRIPT" --check
run_stage "debug-build" "$BUILD_SCRIPT" debug
run_stage "release-apk-aab" "$BUILD_SCRIPT" all

# R8 là kiểm chứng riêng; không lấy assembleRelease thay bằng chứng mapping.
run_stage "explicit-r8" "$GRADLE_BIN" \
  -p "$SRC" \
  -Pandroid.aapt2FromMavenOverride="$AAPT2_BIN" \
  :app:minifyReleaseWithR8 \
  --no-daemon --console=plain

# Ghi artifact lịch sử nguyên văn runner đang thực thi.
cp -p "${BASH_SOURCE[0]}" "$HISTORY_DIR/$SESSION.sh"
chmod 700 "$HISTORY_DIR/$SESSION.sh"

write_atomic "$HISTORY_DIR/$SESSION.md" <<EOF
# $SESSION

- Status: GENERATED
- Objective: Dựng compatibility project cô lập và kiểm chứng build stack.
- Cloud repository: th3h3m0i-del/ten-reepo
- Branch: main
- Baseline commit: ca65d9d21c829fdcd7153bb74d66756168f92b4e
- Approved scope: temporary compatibility project only; product technical configuration remains Pending.
- Project: ~/None/tmp/ctrlui/$SESSION/src
- Build orchestrator: ctrlui/build.sh (read-only; not modified)
- Profile: AGP 9.6.0; Gradle 9.9.4; Kotlin integrated 2.5.0; Compose BOM 2026.12.00; Room3 3.0.3; KSP 2.3.16.
- Android: compileSdk 37; minSdk 26; targetSdk 37; Java/Kotlin bytecode 17.
- Exact executable: $SESSION.sh
- Runtime logs: ~/None/tmp/ctrlui/$SESSION/logs/
- Backup: ~/None/backup/ctrlui/$SESSION/Progress.md.before
- Runtime status: GENERATED — awaiting Bosz output review.
- Cloud status: LOCAL ONLY — awaiting user synchronization.
EOF

python3 - "$PROGRESS" "$SESSION" <<'PY'
from pathlib import Path
import os
import sys
import tempfile

path = Path(sys.argv[1])
session = sys.argv[2]
text = path.read_text(encoding="utf-8")
marker = f"## Compatibility run — {session}"
if marker not in text:
    addition = (
        f"\n\n{marker}\n\n"
        "- Status: GENERATED; runtime output pending.\n"
        f"- Temporary project: `~/None/tmp/ctrlui/{session}/src/`.\n"
        f"- Command history: `ctrlui/artifacts/command-history/{session}.md` "
        f"and `{session}.sh`.\n"
        "- Product technical configuration remains Pending; this run does not approve or lock it.\n"
    )
    content = text.rstrip() + addition
    fd, candidate = tempfile.mkstemp(prefix=".Progress.atomic.", dir=str(path.parent))
    try:
        with os.fdopen(fd, "w", encoding="utf-8") as stream:
            stream.write(content)
        os.replace(candidate, path)
    except Exception:
        try:
            os.unlink(candidate)
        except FileNotFoundError:
            pass
        raise
PY

# ==================== Report ====================
printf '\nREPORT | SESSION=%s\n' "$SESSION"
printf 'REPORT | STAGE_RESULTS:\n'
cat "$LOG_DIR/stage-results.txt"

printf '\nREPORT | R8_MAPPING:\n'
MAPPING="$SRC/app/build/outputs/mapping/release/mapping.txt"
if [[ -s "$MAPPING" ]]; then
  printf 'R8_MAPPING=FOUND\n'
  sha256sum "$MAPPING"
else
  printf 'R8_MAPPING=NOT_FOUND_OR_EMPTY\n'
fi

printf '\nREPORT | BUILD_OUTPUTS:\n'
find "$SRC/app/build/outputs" -type f \
  \( -name '*.apk' -o -name '*.aab' -o -name 'mapping.txt' \) \
  -exec ls -lh {} \; 2>/dev/null || true

printf '\nREPORT | LOG_FILES:\n'
find "$LOG_DIR" -maxdepth 1 -type f -print | sort

printf '\nREPORT | TOUCHED_FILES:\n'
printf '%s\n' \
  "$PROGRESS" \
  "$HISTORY_DIR/$SESSION.md" \
  "$HISTORY_DIR/$SESSION.sh"

printf '\nREPORT | TEMP_PROJECT_FILES:\n'
find "$SRC" -type f -print | sort

printf '\nREPORT | BACKUP:\n'
ls -lh "$BACKUP_DIR"

printf '\nREPORT | SHA-256:\n'
sha256sum \
  "$PROGRESS" \
  "$HISTORY_DIR/$SESSION.md" \
  "$HISTORY_DIR/$SESSION.sh" \
  "$CTRLUI_TEST_KEYSTORE"

printf '\nREPORT | git status -s && git diff HEAD --stat\n'
git -C "$GIT_ROOT" status -s
git -C "$GIT_ROOT" diff HEAD --stat

printf '\nREPORT | SESSION_COMPLETE=OUTPUT_REQUIRED_FOR_VERDICT\n'
