#!/bin/bash
set -e

# Change directory to project root if run from elsewhere
cd "$(dirname "$0")/../.."

echo "=== 1. Preparing directories ==="
mkdir -p scripts/tests/bin

echo "=== 2. Resolving Android SDK and Gradle Classpath ==="
SDK_DIR=${ANDROID_HOME:-${ANDROID_SDK_ROOT:-}}
if [[ -f local.properties ]]; then
  SDK_DIR=$(grep 'sdk.dir' local.properties | cut -d'=' -f2 | xargs)
fi
ANDROID_JAR=$(ls -1d "$SDK_DIR"/platforms/android-* | sort -V | tail -n1)/android.jar
APP_CLASSES=app/build/intermediates/javac/debug/compileDebugJavaWithJavac/classes
echo "Using Android SDK Platform JAR: $ANDROID_JAR"

# Run Gradle printClasspath task to extract all dependency paths dynamically
GRADLE_CLASSPATH=$(./gradlew -q -I scripts/tests/init.gradle :app:printClasspath | grep "CLASSPATH_ENTRY:" | cut -d':' -f2- | tr '\n' ':')

echo "=== 3. Compiling mock stubs and shadow classes ==="
find scripts/tests/mocks -name "*.java" > compile_mocks.txt
javac -d scripts/tests/bin -cp "$APP_CLASSES:$GRADLE_CLASSPATH:$ANDROID_JAR" @compile_mocks.txt
rm compile_mocks.txt

echo "=== 4. Compiling E2ETestSuite and E2ETestRunner ==="
javac -d scripts/tests/bin \
  -cp "scripts/tests/bin:$APP_CLASSES:$GRADLE_CLASSPATH:$ANDROID_JAR" \
  scripts/tests/E2ETestSuite.java scripts/tests/E2ETestRunner.java

echo "=== 5. Running Headless E2E Test Suite ==="
java -cp "scripts/tests/bin:$APP_CLASSES:$GRADLE_CLASSPATH" \
  scripts.tests.E2ETestRunner
