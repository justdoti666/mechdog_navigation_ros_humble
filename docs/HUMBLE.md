# ROS 2 Humble 适配记录（2026-12-08）

本仓库是 `mechdog_navigation_ros`（局部安全层 ROS2 胶水包）的 **Humble 适配版**：源码零改动，适配集中在脚本与口径。

## 1. 改动（相对 `justdoti666/mechdog_navigation_ros` `3d0889a`）

| 类 | 内容 |
|---|---|
| 脚本（12 个） | `tools/pi_*.sh` 的 `source /opt/ros/jazzy/setup.bash 2>/dev/null` → 自动探测 `for _d in /opt/ros/*/setup.bash; do [ -f "$_d" ] && { source "$_d"; break; }; done`（`pi_stab.sh` 只替换第一条，astra 工作区保留） |
| 文案（7 处） | `hidden_probe.py`×2、`pi_frame_grab.py`、`pi_start_ultrasonic.sh`×2、`docs/材质对照实验协议_2026-10-15.md`×2 → `source /opt/ros/<你的发行版>/setup.bash` |
| 口径 | `CMakeLists.txt:4`、`README.md`（目录/ROS2 版本节）、`docs/HARDWARE_SETUP.md`（版本项勾选）、`tools/README.md` |

**未改**：`.cpp/.h`、CMake 目标、`package.xml`、launch、消息定义、安全判据与阈值。

## 2. 实测（Docker `ros:humble-ros-base`）

- 环境指纹：Ubuntu 22.04.5 / GCC 11.4.0 / CMake 3.22.1 / Python 3.10.12 / rclcpp 16.0.23。
- 三包同级布局（`src/mechdog_navigation` + `src/mechdog_navigation_ros` + `src/mechdog_ultrasonic`）：
  - `colcon build`：3 包全部 Finished；
  - `colcon test-result --verbose`：**79 tests, 0 errors, 0 failures, 0 skipped**；
  - core 独立 `ctest`：**10/10**。
- 发行版探测实测：WSL Ubuntu-24.04 → `jazzy`；Ubuntu-26.04 → `lyrical`；Humble 容器 → `humble`。

## 3. 构建前提

1. **`mechdog_ultrasonic` 必须提到 `src/` 同级**（colcon 不发现嵌套包，否则 `find_package(mechdog_ultrasonic)` 失败）。
2. **换发行版/换机首建前清缓存**：`rm -rf build install log`（`CMakeCache.txt` 会钉死旧发行版路径）。
3. 跨仓版本锁：core `version.h` 须为 `2.9.25 / 20925`（与 `mechdog_navigation` `a86573d` 对齐）。

## 4. 来源

- 基线：`justdoti666/mechdog_navigation_ros` `3d0889a`（2026-11-30，T32 部署硬闸门）。
- 迁移指导：`Humble版本变更指导_2026-12-08.md`（本地文档）。
- 本仓提交：`feat(humble): ROS 2 Humble 适配（发行版无关脚本 + 口径与实测记录）`。
