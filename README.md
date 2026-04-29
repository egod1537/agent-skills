# agent-skills

개인용 Agent Skills 컬렉션. 외부 스킬을 카테고리별로 정리해두고, 환경마다 필요한 것만 골라 적용.

## 구조

```
agent-skills/
├── ros/        ROS2 / 로보틱스
├── cpp/        C++
├── web/        웹 (프론트 + 백엔드)
├── unity/      유니티 / 게임
├── general/    범용 엔지니어링 워크플로우
├── fetch-skills.ps1    외부 스킬 가져오기 (관리자 본인용)
├── apply-skills.ps1    이 레포 → ~/.codex/skills/ 적용 (어느 환경에서든)
└── README.md
```

## 외부 스킬 출처

| 카테고리 | 출처 | 라이센스 |
|---|---|---|
| ros | [dbwls99706/ros2-engineering-skills](https://github.com/dbwls99706/ros2-engineering-skills) | 레포 참조 |
| ros | [arpitg1304/robotics-agent-skills](https://github.com/arpitg1304/robotics-agent-skills) | 레포 참조 |
| ros | [adityakamath/ros2-skill](https://github.com/adityakamath/ros2-skill) | 레포 참조 |
| cpp, unity | [Jeffallan/claude-skills](https://github.com/Jeffallan/claude-skills) | MIT |
| unity | [The1Studio/theone-training-skills](https://github.com/The1Studio/theone-training-skills) | 레포 참조 |
| web | [anthropics/skills](https://github.com/anthropics/skills) (frontend-design) | Apache 2.0 |
| web | [vercel-labs/agent-skills](https://github.com/vercel-labs/agent-skills) | 레포 참조 |
| web | [mcollina/skills](https://github.com/mcollina/skills) | 레포 참조 |
| general | [addyosmani/agent-skills](https://github.com/addyosmani/agent-skills) | MIT |

## 사용법

### 외부 스킬 업데이트 (관리자)

```powershell
.\fetch-skills.ps1 -Force
git add . && git commit -m "update external skills" && git push
```

### 어느 환경에서나 적용 (사용자)

```powershell
git clone https://github.com/<you>/agent-skills.git
cd agent-skills

# 인터랙티브 (GUI로 골라서)
.\apply-skills.ps1

# 또는 전체
.\apply-skills.ps1 -All

# 또는 카테고리만
.\apply-skills.ps1 -Categories ros,unity

# 또는 개별
.\apply-skills.ps1 -Skills cpp/cpp-pro,ros/ros2-engineering-skills

# 또는 목록만 보기
.\apply-skills.ps1 -List

# Claude Code에 적용
.\apply-skills.ps1 -All -Target "$env:USERPROFILE\.claude\skills"
```

## 자체 스킬 추가

본인이 만든 스킬은 해당 카테고리 폴더에 직접 추가:

```
unity/
└── oztale-build/
    ├── SKILL.md
    └── references/
        └── jenkins-troubleshooting.md
```

`apply-skills.ps1`은 외부/자체 구분 없이 SKILL.md 있는 폴더면 다 인식합니다.
