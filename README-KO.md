# GXR Boundary Radius (`v0.1.0-beta.1`)

[English (README.md)](./README.md) | 한국어

> **⚠️ 루팅 필수 (KernelSU / DFRoot)**
> 이 모듈을 사용하려면 Samsung Galaxy XR (`SM-I610`)에 **KernelSU / DFRoot 루팅이 필수**입니다. 순정(미루팅) 기기에서는 설치 및 동작하지 않습니다.
> Samsung Galaxy XR (`SM-I610`) 루팅 방법은 **[GalaxyXR-Forge](https://github.com/AngelDark92/GalaxyXR-Forge)** 가이드를 참고하세요.

Samsung Galaxy XR (`SM-I610`) 전용 KernelSU 런타임 원형 경계 반경 조절 모듈입니다. 별도 메타모듈, 시스템 마운트(`skip_mount`), 원본 시스템 APK 변경이 필요 없습니다.

---

## 지원 기기 및 펌웨어

설치 및 적용 시 기기 모델, 빌드 ID, `XrSystemUI.apk` 체크섬을 엄격히 검증합니다.

| 항목 | 지원 값 |
| :--- | :--- |
| **기기** | Samsung Galaxy XR (`SM-I610`) |
| **빌드 ID** | `UML2.260301.001.I610UEU2AZF3` |
| **`XrSystemUI.apk` SHA-256** | `0739dfbcd7c4df03cf3396b0c1f5101ce1e854af9eb20302600adbbef70a6532` |
| **모듈 버전** | `0.1.0-beta.1` (`versionCode=10001`) |
| **제작자** | JINDESU |
| **모듈 경로** | `/data/adb/modules/gxr_boundary_radius` |

---

## 주요 기능

- **원형 경계 반경 조절**: `0.5m`~`10.0m` 범위, `0.1m` 간격으로 설정할 수 있습니다 (**큰 경계**에만 적용되며, **작은 경계**는 기존 `1.5m` 유지).
- **재부팅 없는 즉시 적용**: Android API 도우미(`float-overlay.jar`)가 임시 float 오버레이를 등록해 반경을 다시 읽게 한 뒤 즉시 제거합니다.
- **WebUI 5개 언어 지원 (오프라인)**:
  - 기본값은 **`시스템 (자동)`**이며, OS/WebView의 `navigator.languages` / `navigator.language` 우선순위에 따라 자동 판별하고 `languagechange` 이벤트에 즉시 반응합니다 (미지원 언어는 영어 fallback).
  - **한국어 (`한국어`)**, **일본어 (`日本語`)**, **영어 (`English`)**, **중국어 (`中文`)** 수동 전환을 지원하며 `localStorage`에 저장됩니다.
  - 외부 CDN이나 네트워크 의존성이 없는 완전 오프라인 HTML/CSS/JS 구성입니다.
- **안전한 기본 상태 및 복원**: 설치 직후 기본 비활성(`disable`) 상태로 시작하며, `2.0m` 기본값 복원, 비활성화/삭제 시 자동 복원, 전원 재시작 복원을 지원합니다.

---

## 설치 및 사용 방법

1. Samsung Galaxy XR (`SM-I610`, 빌드 `UML2.260301.001.I610UEU2AZF3`)에 KernelSU / DFRoot 루팅을 먼저 완료하세요 ([GalaxyXR-Forge](https://github.com/AngelDark92/GalaxyXR-Forge) 참고).
2. 릴리즈에서 `galaxyXR-boundary-radius-v0.1.0-beta.1.zip` 파일을 다운로드합니다.
3. **KernelSU Manager** → **모듈** → **설치**에서 `galaxyXR-boundary-radius-v0.1.0-beta.1.zip`을 플래싱합니다.
   - 안전을 위해 모듈은 **비활성화** 상태로 설치됩니다.
4. KernelSU Manager에서 `GXR Boundary Radius` 모듈을 **활성화**합니다 (비활성 상태에서는 저장이 거부됩니다).
5. 모듈의 **WebUI**를 열어 원하는 반경(`0.5m`~`10.0m`, `0.1m` 단위)을 입력하거나 슬라이더로 조절한 뒤 **저장**을 누릅니다.
   - 하단 상태 화면(`saved_dm`, `runtime_radius`, `guardian_radius`, `armed`, `module_enabled`)에서 적용된 런타임 반경을 확인합니다.
6. Galaxy XR **안전 영역** 설정에서 **크게**를 선택하세요. 작은 경계를 사용 중이라면 크게로 전환할 때 적용됩니다.

---

## 동작 방식 및 복원 방법

- **임시 오버레이 적용**: `control.sh`가 `app_process`로 `float-overlay.jar`를 실행해 임시 오버레이(`com.android.shell:GxrBoundaryRuntime`)를 등록하고, 반경 캐시 갱신을 위해 `guardian_radius`를 잠시 `1 → 0 → 1`로 전환한 뒤 `dumpsys`의 `boundaryRadiusMeters`를 검증하고 임시 오버레이를 즉시 제거합니다.
- **프로세스 캐시 유지**: 기본 시스템 리소스는 변경되지 않으며 현재 실행 중인 SystemUI 프로세스 캐시에만 변경값이 유지됩니다. SystemUI가 새로 시작되더라도 모듈이 활성화되어 있고 `armed=1`이면 감시 스크립트(`service.sh`)가 자동으로 재적용합니다.
- **적용 중 조작 주의**: 갱신 중에는 큰 경계 선택을 잠시 작게 전환했다가 원래대로 돌립니다. 이 짧은 구간에는 안전 영역 크기를 직접 바꾸지 마세요. 바닥 높이·중심·경계 활성화 설정은 변경하지 않습니다.
- **기본값(`2.0m`) 복원**:
  - WebUI에서 **기본값 2m 저장** 실행, 또는
  - KernelSU에서 모듈 **비활성화** (`service.sh` 감시 프로세스가 실행 중이면 수 초 내 자동 복원), 또는
  - 감시 프로세스가 종료되어 반영되지 않는 경우 안전 영역 크기를 **작게 → 크게** 전환하거나 **전원을 완전히 껐다 켜기**, 또는
  - 모듈 **삭제** (`uninstall.sh`가 `control.sh restore` 실행).

---

## CLI 대체 명령 (루트 셸)

WebUI 외에 루트 셸(`adb shell su -c ...` 또는 터미널)에서도 직접 조회·적용·복원할 수 있습니다.

```sh
# 현재 상태 확인 (saved_dm, runtime_radius, guardian_radius, armed, module_enabled)
sh /data/adb/modules/gxr_boundary_radius/control.sh status

# 반경 저장 및 적용 (데시미터 정수 5..100, 예: 30 = 3.0m)
sh /data/adb/modules/gxr_boundary_radius/control.sh save 30

# 기본값 2.0m 복원 및 임시 오버레이 정리
sh /data/adb/modules/gxr_boundary_radius/control.sh restore
```

---

## 알려진 제한 사항 및 주의사항

- **실험 배포본 — 실제 시각 거리 검증 필요**: 실기에서 관리 런타임 `boundaryRadiusMeters` 변경(`2.0m → 2.1m → 3.0m → 2.0m` 복원), 임시 오버레이 정리, 잘못된 입력 차단은 확인했으나, 실제 헤드셋 착용 시 경계 표시 위치·경고 거리·패스스루 전환 거리 및 장시간 동작은 사용자 실기 확인이 필요합니다.
- **저조도 6DoF SLAM 트래킹 재인식과 모듈 폴링 구분**: 어둡거나 특징점이 부족한 환경에서는 Galaxy XR의 6DoF SLAM 트래킹 자체가 흔들리거나 경계 재인식(relocalization)이 발생할 수 있습니다. 이는 본 모듈의 `service.sh` 4초 주기 반경 폴링과는 별개의 헤드셋 SLAM/조명 동작이므로 혼동하지 않도록 유의하세요.
- **적용 구간 중 전원 손실**: 정상 적용 후에는 임시 오버레이가 즉시 제거됩니다. 다만 등록~제거 사이의 매우 짧은 구간에 전원 손실이나 강제 종료가 발생하면 임시 오버레이 항목이 남을 수 있으므로, 이 경우 **기본값 2m 저장** 또는 `control.sh restore`로 정리하세요.
- **펌웨어 업데이트 전 조치**: OTA/펌웨어 업데이트 전에는 모듈을 비활성화하거나 삭제한 뒤 진행하세요. 다른 빌드 ID나 `XrSystemUI.apk` 해시에서는 안전을 위해 동작을 차단합니다.
