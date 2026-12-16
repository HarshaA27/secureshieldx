#!/usr/bin/env bash
# ==============================================================================
# Cross-Stack Backend & Application Technology Auto-Detector
# Supports: Spring Boot, Node.js/Express/NestJS, Django/Flask/FastAPI,
#           Laravel, ASP.NET, Go, Ruby on Rails, and Flutter/Firebase BaaS.
# ==============================================================================
set -euo pipefail

STACKS=()
SEMGREP_CONFIGS=("p/secrets" "p/owasp-top-ten")

echo "=== Detecting Backend & Application Technology Stack ==="

if [ -f "pom.xml" ] || [ -f "build.gradle" ] || [ -f "build.gradle.kts" ]; then
  if grep -qiE "spring-boot|springframework" pom.xml build.gradle build.gradle.kts 2>/dev/null; then
    STACKS+=("java-spring-boot")
    SEMGREP_CONFIGS+=("p/java")
  elif [ -f "android/app/build.gradle.kts" ] || [ -f "android/app/build.gradle" ]; then
    STACKS+=("android-kotlin-gradle")
    SEMGREP_CONFIGS+=("p/kotlin")
  fi
fi

if [ -f "package.json" ] || find . -maxdepth 3 -name "package.json" -not -path "*/node_modules/*" | grep -q .; then
  if grep -rqiE "\"@nestjs/core\"|\"express\"|\"fastify\"|\"koa\"" . --include="package.json" --exclude-dir=node_modules 2>/dev/null; then
    STACKS+=("nodejs-backend")
    SEMGREP_CONFIGS+=("p/javascript" "p/typescript" "p/nodejs")
  else
    STACKS+=("nodejs-tooling")
    SEMGREP_CONFIGS+=("p/javascript")
  fi
fi

if [ -f "requirements.txt" ] || [ -f "pyproject.toml" ] || [ -f "Pipfile" ]; then
  if grep -rqiE "django|flask|fastapi" requirements.txt pyproject.toml Pipfile 2>/dev/null; then
    STACKS+=("python-backend")
    SEMGREP_CONFIGS+=("p/python")
  else
    STACKS+=("python-scripts")
    SEMGREP_CONFIGS+=("p/python")
  fi
fi

if [ -f "composer.json" ] && grep -qi "laravel" composer.json 2>/dev/null; then
  STACKS+=("php-laravel")
  SEMGREP_CONFIGS+=("p/php")
fi

if find . -maxdepth 3 -name "*.csproj" 2>/dev/null | grep -q .; then
  STACKS+=("dotnet-aspnet")
  SEMGREP_CONFIGS+=("p/csharp")
fi

if [ -f "go.mod" ]; then
  STACKS+=("go-backend")
  SEMGREP_CONFIGS+=("p/golang")
fi

if [ -f "Gemfile" ] && grep -qi "rails" Gemfile 2>/dev/null; then
  STACKS+=("ruby-on-rails")
  SEMGREP_CONFIGS+=("p/ruby")
fi

if [ -f "pubspec.yaml" ]; then
  STACKS+=("flutter-dart")
  if grep -qiE "firebase_auth|cloud_firestore|firebase_core" pubspec.yaml 2>/dev/null; then
    STACKS+=("firebase-baas")
  fi
fi

if [ ${#STACKS[@]} -eq 0 ]; then
  STACKS+=("generic-rest-or-polyglot")
fi

DETECTED_STACKS=$(IFS=","; echo "${STACKS[*]}")
SEMGREP_ARGS=$(printf -- "--config %s " "${SEMGREP_CONFIGS[@]}")

echo "Detected Stacks: $DETECTED_STACKS"
echo "Semgrep Configs: $SEMGREP_ARGS"

if [ -n "${GITHUB_OUTPUT:-}" ]; then
  echo "stacks=$DETECTED_STACKS" >> "$GITHUB_OUTPUT"
  echo "semgrep_args=$SEMGREP_ARGS" >> "$GITHUB_OUTPUT"
fi
