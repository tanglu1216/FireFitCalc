# Gradle 安装指南（Windows）

## 方法一：使用 Scoop 安装（推荐）⭐

### 1. 安装 Scoop

打开 **PowerShell**（不需要管理员权限），执行：

```powershell
# 设置执行策略
Set-ExecutionPolicy RemoteSigned -Scope CurrentUser

# 安装 Scoop
irm get.scoop.sh | iex
```

### 2. 安装 Gradle

```powershell
scoop install gradle
```

### 3. 验证安装

```powershell
gradle -v
```

**预期输出：**
```
------------------------------------------------------------
Gradle 8.5
------------------------------------------------------------
Build time:   2023-11-29 14:08:57 UTC
...
```

✅ **完成！现在可以直接使用 `gradle` 命令了。**

---

## 方法二：手动安装 Gradle

### 1. 下载 Gradle

访问官网下载页面：**https://gradle.org/releases/**

或者直接下载最新版本：
- Gradle 8.5: https://services.gradle.org/distributions/gradle-8.5-bin.zip
- Gradle 7.6: https://services.gradle.org/distributions/gradle-7.6-bin.zip

**建议下载 `gradle-7.6-bin.zip`**（兼容性更好）

### 2. 解压到目录

将下载的 zip 文件解压到一个固定位置，例如：

```
C:\Gradle\gradle-7.6
```

解压后目录结构：
```
C:\Gradle\gradle-7.6\
├── bin\
│   ├── gradle.bat
│   └── gradle
├── lib\
└── ...
```

### 3. 配置环境变量

**方式 A：使用 PowerShell（推荐）**

在 PowerShell（管理员）中执行：

```powershell
# 设置 GRADLE_HOME
[System.Environment]::SetEnvironmentVariable('GRADLE_HOME', 'C:\Gradle\gradle-7.6', 'User')

# 添加到 PATH
$path = [System.Environment]::GetEnvironmentVariable('Path', 'User')
[System.Environment]::SetEnvironmentVariable('Path', "$path;C:\Gradle\gradle-7.6\bin", 'User')

# 刷新环境变量（重启 PowerShell 后生效）
```

**方式 B：使用图形界面**

1. 右键点击 **此电脑** → **属性**
2. 点击 **高级系统设置**
3. 点击 **环境变量**
4. 在 **用户变量** 中：
   - 点击 **新建**
   - 变量名：`GRADLE_HOME`
   - 变量值：`C:\Gradle\gradle-7.6`
   - 点击 **确定**

5. 编辑 **Path** 变量：
   - 找到 `Path` 变量，点击 **编辑**
   - 点击 **新建**
   - 添加：`%GRADLE_HOME%\bin`
   - 点击 **确定**

6. 一路点击 **确定** 关闭所有窗口

### 4. 验证安装

**重新打开** PowerShell 或命令提示符，执行：

```cmd
gradle -v
```

如果显示版本信息，说明安装成功！

---

## 方法三：使用 Chocolatey 安装

如果你已经安装了 Chocolatey，可以使用：

### 1. 安装 Chocolatey（如果还没有）

在 PowerShell（管理员）中执行：

```powershell
Set-ExecutionPolicy Bypass -Scope Process -Force
[System.Net.ServicePointManager]::SecurityProtocol = [System.Net.ServicePointManager]::SecurityProtocol -bor 3072
iex ((New-Object System.Net.WebClient).DownloadString('https://community.chocolatey.org/install.ps1'))
```

### 2. 安装 Gradle

```powershell
choco install gradle
```

### 3. 验证安装

```powershell
gradle -v
```

---

## 配置 Gradle 国内镜像（可选，加速下载）

创建或编辑文件：`C:\Users\你的用户名\.gradle\init.gradle`

```groovy
allprojects {
    repositories {
        // 阿里云镜像
        maven { url 'https://maven.aliyun.com/repository/public/' }
        maven { url 'https://maven.aliyun.com/repository/central' }
        maven { url 'https://maven.aliyun.com/repository/google' }
        maven { url 'https://maven.aliyun.com/repository/gradle-plugin' }
        
        // 原始仓库作为备用
        mavenCentral()
        google()
    }
}
```

---

## 常见问题

### Q1: 提示 'gradle' 不是内部或外部命令

**原因：** 环境变量未生效

**解决：**
1. 完全关闭所有命令行窗口
2. 重新打开新的 PowerShell 或 CMD
3. 再次执行 `gradle -v`

### Q2: 提示找不到 JAVA_HOME

**原因：** 未安装 JDK 或未配置 JAVA_HOME

**解决：**

```powershell
# 检查 Java 是否安装
java -version

# 设置 JAVA_HOME（替换为你的 JDK 路径）
[System.Environment]::SetEnvironmentVariable('JAVA_HOME', 'C:\Program Files\Java\jdk1.8.0_xxx', 'User')
```

### Q3: Gradle 下载依赖很慢

**解决：** 使用上面的国内镜像配置

---

## 为 JCat 项目生成 Gradle Wrapper（推荐）

安装 Gradle 后，为项目生成 Wrapper，这样以后就不需要系统 Gradle 了：

```powershell
# 切换到项目目录
cd F:\IdeaWorkapce\jCat-main

# 生成 Wrapper
gradle wrapper --gradle-version 7.6

# 之后就可以使用项目自带的 Wrapper 了
.\gradlew.bat :jcat-boot:build
```

生成的文件：
```
jCat-main/
├── gradlew          # Linux/Mac 脚本
├── gradlew.bat      # Windows 脚本
└── gradle/
    └── wrapper/
        ├── gradle-wrapper.jar
        └── gradle-wrapper.properties
```

**优点：**
- ✅ 团队成员无需安装 Gradle
- ✅ 确保所有人使用相同版本
- ✅ 更容易构建和分享项目

---

## 推荐安装顺序

1. **首选：Scoop** → 最简单，一键安装
2. **备选：手动安装** → 完全控制，适合离线环境
3. **安装后：生成 Wrapper** → 项目自包含，不依赖系统 Gradle

---

## 下一步：构建 JCat

安装 Gradle 后，回到项目目录执行：

```powershell
cd F:\IdeaWorkapce\jCat-main

# 构建 jcat-boot
gradle :jcat-boot:build

# 或构建完整产品
gradle buildProduct
```

**输出位置：**
```
jcat-boot/build/libs/jcat-boot-0.1-SNAPSHOT.jar
```

或

```
build/
├── jcat-boot.jar
└── lib/
    └── jCat-agent.jar
```

---

**祝你安装顺利！有问题随时问我。** 🚀

