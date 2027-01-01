# NexTap 离线模拟手柄

在 Mac 上拖动摇杆，画出一段轨迹。松手时，光点停在原地。试着用同样的时间沿相同方向移动两次，第二次先按住 Shift，比较两段轨迹的长度。

![虚拟摇杆和坐标轨迹](Preview/pad.png)

这是一个独立的 SwiftUI 教学应用，全部练习在本机窗口中完成。示例只使用虚构坐标，无需联网、登录、摄像头或外接设备。程序没有设备通信接口，也不会保存输入记录或轨迹文件。

## 运行

需要 Apple 芯片的 Mac、macOS 14 或更高版本，以及带 Swift 5.9 或以上版本编译器的 Xcode 或命令行工具。

1. 在 GitHub 选择 **Code → Download ZIP**，解压后在项目文件夹打开终端。
2. 运行以下命令，先测试，再编译。

```sh
zsh Tests/run.command
zsh build.command
```

3. 在 `build` 文件夹中双击 **NexTap 离线模拟手柄.app**。构建脚本仅给本地生成的应用做临时签名。再次构建时可选用新路径，例如 `zsh build.command "build/练习版.app"`。

## 坐标轨迹

| 操作 | 效果 |
| --- | --- |
| 拖动摇杆，或按方向键、WASD | 在虚拟网格上移动光点。向右和向下为正方向 |
| 手柄模式 | 短按单步，长按连续移动，可调步长 |
| 直控模式 | 按住连续移动，摇杆靠近圆心时减速 |
| 先按住 Shift 再移动 | 以较小步长和较低速度精调 |
| 空格 / Esc | 空格切换暂停和继续，Esc 暂停 |
| 回到中心 / 清空轨迹 | 前者回到画布中心，后者保留当前位置 |

运动只发生在当前练习窗口内。切换练习页或窗口失去焦点时，模拟输入停止。轨迹在内存中最多保留 600 个点。图中的格数和速度都使用虚拟单位。

## 四点拟合

前三个点确定一个二维仿射变换。第四个点用于独立检验。移动偏移滑块，观察橙色圆圈到白色十字的距离，再按「偏移归零」检查误差。

![四点拟合与独立检验](Preview/fit.png)

## 任务预演

选择圆形、方形、三角形或菱形，点击「预演路线」，查看两次转向的位置与三段折线的总长度。换一个目标，比较路线的变化。

![虚拟图形和任务预演](Preview/route.png)

## 阅读代码

- [Motion.swift](Sources/Motion.swift) 处理方向、步长、摇杆死区、暂停与边界。
- [Stage.swift](Sources/Stage.swift) 和 [Dial.swift](Sources/Dial.swift) 绘制网格、轨迹与摇杆。
- [Lab.swift](Sources/Lab.swift) 演示几何拟合和路线计算。
- [Tests](Tests) 覆盖移动逻辑、四点拟合、虚拟路线和切换页面时的输入中断。

## English

An offline macOS joystick simulator in SwiftUI. Practice movement on a virtual grid, explore a three-point affine fit with an independent fourth point, and preview paths to geometric targets. All examples are synthetic. No hardware, camera, network service, or third-party packages are required.
