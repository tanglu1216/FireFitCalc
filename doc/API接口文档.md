# JCat API 接口文档

## 基本信息

**Base URL:** `http://{host}:{port}/jCat/api`

**默认端口:** `3426`

**数据格式:** JSON

**字符编码:** UTF-8

---

## 目录

1. [通用说明](#1-通用说明)
2. [系统信息接口](#2-系统信息接口)
3. [控制台接口](#3-控制台接口)
4. [资源管理接口](#4-资源管理接口)
5. [文件管理接口](#5-文件管理接口)
6. [错误码说明](#6-错误码说明)

---

## 1. 通用说明

### 1.1 请求方式

所有接口均支持 GET 请求，参数通过 Query String 传递。

### 1.2 响应格式

**成功响应：**
```json
{
  "data": "响应数据"
}
```

或直接返回数据（无包装）：
```json
{
  "sessionId": "12345"
}
```

**错误响应：**
```json
{
  "message": "错误信息"
}
```

### 1.3 CORS 支持

所有接口已启用 CORS，允许跨域访问。

响应头包含：
```
Access-Control-Allow-Origin: *
Access-Control-Allow-Headers: Content-Type, Authorization
```

---

## 2. 系统信息接口

### 2.1 获取系统信息

**接口地址:** `/api/info`

**请求方式:** GET

**功能说明:** 获取 Agent 的运行信息

**请求参数:** 无

**响应示例:**
```json
{
  "port": "3426",
  "ip": "0.0.0.0",
  "processName": "12345@hostname",
  "pid": "12345",
  "context": "/jCat"
}
```

**字段说明:**

| 字段 | 类型 | 说明 |
|------|------|------|
| port | String | HTTP 服务器端口 |
| ip | String | 绑定的 IP 地址 |
| processName | String | JVM 进程名称 |
| pid | String | 进程 ID |
| context | String | 上下文路径 |

---

## 3. 控制台接口

### 3.1 获取所有类加载器

**接口地址:** `/api/console/allClassLoader`

**请求方式:** GET

**功能说明:** 获取 JVM 中所有的类加载器列表

**请求参数:** 无

**响应示例:**
```json
[
  {
    "type": "org.springframework.boot.loader.LaunchedURLClassLoader",
    "id": "123456789",
    "default": true
  },
  {
    "type": "sun.misc.Launcher$AppClassLoader",
    "id": "987654321",
    "default": false
  }
]
```

**字段说明:**

| 字段 | 类型 | 说明 |
|------|------|------|
| type | String | 类加载器的完整类名 |
| id | String | 类加载器的唯一标识（identityHashCode） |
| default | Boolean | 是否为默认类加载器 |

**说明:**
- 默认类加载器会自动选择包含 Spring/JDBC 等常用框架的类加载器
- 用户可以选择不同的类加载器来访问不同的类

---

### 3.2 打开会话

**接口地址:** `/api/console/open`

**请求方式:** GET

**功能说明:** 创建一个新的 Groovy Shell 会话

**请求参数:**

| 参数 | 类型 | 必填 | 说明 |
|------|------|------|------|
| loaderId | String | 是 | 类加载器 ID（从 allClassLoader 接口获取） |

**请求示例:**
```
GET /api/console/open?loaderId=123456789
```

**响应示例:**
```json
{
  "sessionId": "987654321"
}
```

**字段说明:**

| 字段 | 类型 | 说明 |
|------|------|------|
| sessionId | String | 会话唯一标识，后续请求需要携带 |

**注意事项:**
- 每个会话独立，变量不共享
- 会话会占用内存，使用完毕应及时关闭
- 建议单个页面只创建一个会话

---

### 3.3 执行代码

**接口地址:** `/api/console/eval`

**请求方式:** GET

**功能说明:** 在指定会话中执行 Groovy 代码

**请求参数:**

| 参数 | 类型 | 必填 | 说明 |
|------|------|------|------|
| sessionId | String | 是 | 会话 ID |
| code | String | 是 | 要执行的 Groovy 代码 |

**请求示例:**
```
GET /api/console/eval?sessionId=987654321&code=1%2B1
```

**成功响应示例 - 基本类型:**
```json
{
  "id": "1",
  "objectId": null,
  "type": "java.lang.Integer",
  "flag": "root",
  "name": null,
  "value": "2",
  "children": null,
  "path": null,
  "childSize": null,
  "atomic": true
}
```

**成功响应示例 - 对象:**
```json
{
  "id": "1",
  "objectId": "1a2b3c",
  "type": "cn.coderead.User",
  "flag": "root",
  "name": null,
  "value": "User(name=张三, age=25)",
  "children": [],
  "path": "123456789",
  "childSize": null,
  "atomic": false
}
```

**错误响应示例:**
```json
{
  "errorType": "groovy.lang.MissingPropertyException",
  "errorMessage": "No such property: xxx",
  "errorStack": "groovy.lang.MissingPropertyException: No such property: xxx\n\tat Script1.run(Script1.groovy:1)\n\t..."
}
```

**字段说明:**

| 字段 | 类型 | 说明 |
|------|------|------|
| id | String | UI 显示用的唯一标识 |
| objectId | String | 对象哈希码（36进制） |
| type | String | 对象的完整类名 |
| flag | String | 节点类型：root/property/index/entry |
| name | String | 属性名或索引 |
| value | String | toString() 的值（截断到200字符） |
| children | Array | 子节点列表（延迟加载时为空数组） |
| path | String | 对象访问路径，用于获取详情 |
| childSize | Integer | 子元素数量（集合/数组） |
| atomic | Boolean | 是否为基本类型（String、Integer等） |

---

### 3.4 获取对象详情

**接口地址:** `/api/console/detail`

**请求方式:** GET

**功能说明:** 获取对象的详细信息（字段、数组元素、集合元素等）

**请求参数:**

| 参数 | 类型 | 必填 | 说明 |
|------|------|------|------|
| sessionId | String | 是 | 会话 ID |
| objectPath | String | 是 | 对象路径（从 eval 响应中获取） |
| level | Integer | 否 | 递归深度（默认 0） |
| begin | Integer | 否 | 数组/集合起始索引（默认 -1） |
| size | Integer | 否 | 数组/集合加载数量（默认 -1） |

**请求示例:**
```
GET /api/console/detail?sessionId=987654321&objectPath=/123456789&level=1
```

**响应示例 - 对象属性:**
```json
[
  {
    "id": "1",
    "objectId": "abc123",
    "type": "java.lang.String",
    "flag": "property",
    "name": "name",
    "value": "张三",
    "children": null,
    "path": "/123456789/12345678",
    "childSize": null,
    "atomic": true
  },
  {
    "id": "2",
    "objectId": "def456",
    "type": "java.lang.Integer",
    "flag": "property",
    "name": "age",
    "value": "25",
    "children": null,
    "path": "/123456789/87654321",
    "childSize": null,
    "atomic": true
  }
]
```

**响应示例 - 数组元素:**
```json
[
  {
    "id": "1",
    "objectId": "aaa111",
    "type": "java.lang.String",
    "flag": "index",
    "name": "0",
    "value": "元素1",
    "children": null,
    "path": "/123456789/0",
    "childSize": null,
    "atomic": true
  },
  {
    "id": "2",
    "objectId": "bbb222",
    "type": "java.lang.String",
    "flag": "index",
    "name": "1",
    "value": "元素2",
    "children": null,
    "path": "/123456789/10",
    "childSize": null,
    "atomic": true
  }
]
```

**响应示例 - Map 条目:**
```json
[
  {
    "id": "1",
    "objectId": "entry1",
    "type": "java.util.HashMap$Node",
    "flag": "entry",
    "name": null,
    "value": null,
    "children": [
      {
        "id": "2",
        "objectId": "key1",
        "type": "java.lang.String",
        "flag": null,
        "name": "key",
        "value": "userId",
        "children": null,
        "path": "/123456789/12340/0",
        "childSize": null,
        "atomic": true
      },
      {
        "id": "3",
        "objectId": "value1",
        "type": "java.lang.Integer",
        "flag": null,
        "name": "value",
        "value": "1001",
        "children": null,
        "path": "/123456789/12340/10",
        "childSize": null,
        "atomic": true
      }
    ],
    "path": "/123456789/12340",
    "childSize": null,
    "atomic": false
  }
]
```

**说明:**
- `objectPath` 格式：`/{objectHash}/{fieldOffset1}/{fieldOffset2}/...`
- `flag` 值说明：
  - `root` - 执行结果根对象
  - `property` - 对象的字段
  - `index` - 数组/List 的索引
  - `entry` - Map 的条目
- 数组索引路径规则：索引值 × 10（避免与字段偏移冲突）
- Map 的 key 路径：key 的 identityHashCode × 10

---

### 3.5 关闭会话

**接口地址:** `/api/console/close`

**请求方式:** GET

**功能说明:** 关闭指定会话，释放资源

**请求参数:**

| 参数 | 类型 | 必填 | 说明 |
|------|------|------|------|
| sessionId | String | 是 | 会话 ID |

**请求示例:**
```
GET /api/console/close?sessionId=987654321
```

**响应示例:**
```json
"ok"
```

---

### 3.6 代码语法分析

**接口地址:** `/api/console/analysis`

**请求方式:** GET

**功能说明:** 检查 Groovy 代码的语法错误

**请求参数:**

| 参数 | 类型 | 必填 | 说明 |
|------|------|------|------|
| sessionId | String | 是 | 会话 ID |
| code | String | 是 | 要检查的代码 |

**请求示例:**
```
GET /api/console/analysis?sessionId=987654321&code=def%20x%20%3D
```

**成功响应（无错误）:**
```json
[]
```

**错误响应:**
```json
[
  {
    "message": "unexpected token: <EOF>",
    "severity": "error",
    "startLine": 1,
    "startColumn": 9,
    "endLine": 1,
    "endColumn": 9
  }
]
```

**字段说明:**

| 字段 | 类型 | 说明 |
|------|------|------|
| message | String | 错误描述 |
| severity | String | 严重级别：error/warning/info |
| startLine | Integer | 错误开始行号 |
| startColumn | Integer | 错误开始列号 |
| endLine | Integer | 错误结束行号 |
| endColumn | Integer | 错误结束列号 |

---

### 3.7 代码补全

**接口地址:** `/api/console/completion`

**请求方式:** GET

**功能说明:** 获取代码补全建议

**请求参数（方式一 - 基于光标位置）:**

| 参数 | 类型 | 必填 | 说明 |
|------|------|------|------|
| sessionId | String | 是 | 会话 ID |
| cursor | String | 是 | 光标位置，格式：`行号,列号`（从0开始） |
| max | Integer | 否 | 最大返回数量（默认 100） |

**请求参数（方式二 - 基于关键字）:**

| 参数 | 类型 | 必填 | 说明 |
|------|------|------|------|
| sessionId | String | 是 | 会话 ID |
| keyword | String | 是 | 关键字 |
| max | Integer | 否 | 最大返回数量（默认 100） |

**请求示例（光标位置）:**
```
GET /api/console/completion?sessionId=987654321&cursor=0,10
```

**请求示例（关键字）:**
```
GET /api/console/completion?sessionId=987654321&keyword=get
```

**响应示例:**
```json
[
  {
    "label": "getName",
    "kind": "Method",
    "detail": "String getName()",
    "documentation": "获取用户名称",
    "insertText": "getName()",
    "sortText": "0getName"
  },
  {
    "label": "getAge",
    "kind": "Method",
    "detail": "int getAge()",
    "documentation": "获取年龄",
    "insertText": "getAge()",
    "sortText": "0getAge"
  }
]
```

**字段说明:**

| 字段 | 类型 | 说明 |
|------|------|------|
| label | String | 显示的标签 |
| kind | String | 类型：Method/Field/Class/Variable |
| detail | String | 详细签名 |
| documentation | String | 文档说明 |
| insertText | String | 插入的文本 |
| sortText | String | 排序文本（影响显示顺序） |

---

## 4. 资源管理接口

### 4.1 获取所有已加载类

**接口地址:** `/api/resource/allClass`

**请求方式:** GET

**功能说明:** 获取 JVM 中所有已加载的类列表

**请求参数:** 无

**响应示例:**
```json
[
  {
    "loadId": 123456789,
    "classId": 987654321,
    "className": "cn.coderead.User"
  },
  {
    "loadId": 123456789,
    "classId": 987654322,
    "className": "cn.coderead.Order"
  }
]
```

**字段说明:**

| 字段 | 类型 | 说明 |
|------|------|------|
| loadId | Long | 类加载器的 ID |
| classId | Long | 类的唯一 ID |
| className | String | 类的全限定名 |

**说明:**
- 不包含数组类（类名以 `[` 开头）
- 不包含 Lambda 类（类名包含 `$$Lambda$`）

---

### 4.2 反编译类

**接口地址:** `/api/resource/decompilerClass`

**请求方式:** GET

**功能说明:** 反编译指定类的字节码为 Java 源代码

**请求参数:**

| 参数 | 类型 | 必填 | 说明 |
|------|------|------|------|
| classId | String | 是 | 类 ID（从 allClass 接口获取） |

**请求示例:**
```
GET /api/resource/decompilerClass?classId=987654321
```

**响应示例:**
```java
package cn.coderead;

public class User {
    private String name;
    private int age;
    
    public User() {
    }
    
    public String getName() {
        return this.name;
    }
    
    public void setName(String name) {
        this.name = name;
    }
    
    public int getAge() {
        return this.age;
    }
    
    public void setAge(int age) {
        this.age = age;
    }
}
```

**说明:**
- 使用 JD-Core 进行反编译
- 反编译可能失败（加密、混淆等情况）

---

## 5. 文件管理接口

### 5.1 保存文件

**接口地址:** `/api/console/file/save`

**请求方式:** GET

**功能说明:** 保存代码文件到本地 `~/.jCat` 目录

**请求参数:**

| 参数 | 类型 | 必填 | 说明 |
|------|------|------|------|
| file | String | 是 | 文件路径（相对于 ~/.jCat） |
| text | String | 是 | 文件内容 |

**请求示例:**
```
GET /api/console/file/save?file=code/test.groovy&text=println%20%27hello%27
```

**响应示例:**
```json
"/Users/username/.jCat/code/test.groovy"
```

**说明:**
- 文件路径自动拼接到 `~/.jCat` 目录下
- 如果目录不存在，会自动创建
- 文件已存在时会覆盖

---

### 5.2 打开文件

**接口地址:** `/api/console/file/open`

**请求方式:** GET

**功能说明:** 读取已保存的文件内容

**请求参数:**

| 参数 | 类型 | 必填 | 说明 |
|------|------|------|------|
| path | String | 是 | 文件路径（相对于 ~/.jCat） |

**请求示例:**
```
GET /api/console/file/open?path=code/test.groovy
```

**响应示例:**
```
println 'hello'
```

**说明:**
- 返回文件的原始文本内容（非 JSON）
- 文件不存在时返回错误

---

### 5.3 查找文件

**接口地址:** `/api/console/file/find`

**请求方式:** GET

**功能说明:** 查找指定目录下的文件

**请求参数:**

| 参数 | 类型 | 必填 | 说明 |
|------|------|------|------|
| parent | String | 是 | 父目录（相对于 ~/.jCat） |
| suffix | String | 否 | 文件后缀过滤（如 .groovy） |

**请求示例:**
```
GET /api/console/file/find?parent=code&suffix=.groovy
```

**响应示例:**
```json
[
  "/code/test.groovy",
  "/code/utils/StringUtil.groovy",
  "/code/examples/spring.groovy"
]
```

**说明:**
- 返回相对于 `~/.jCat` 的路径
- 目录不存在时返回空数组
- 递归查找所有子目录

---

## 6. 错误码说明

### 6.1 HTTP 状态码

| 状态码 | 说明 |
|--------|------|
| 200 | 成功 |
| 404 | 接口不存在 |
| 500 | 服务器内部错误 |

### 6.2 业务错误信息

错误响应格式：
```json
{
  "message": "具体错误信息"
}
```

**常见错误：**

| 错误信息 | 原因 | 解决方法 |
|---------|------|---------|
| 找不到会话:{sessionId} | 会话不存在或已关闭 | 重新打开会话 |
| 找不到变量:{varName} | 变量未定义 | 检查代码逻辑 |
| 找不到classLoader:{id} | 类加载器 ID 无效 | 重新获取类加载器列表 |
| 参数'xxx'不能为空 | 必填参数缺失 | 检查请求参数 |
| 文件不存在:{path} | 文件路径无效 | 检查文件路径 |
| 无效的对象路径:{path} | 对象路径格式错误 | 检查路径格式 |

---

## 7. 使用示例

### 7.1 完整工作流程

```javascript
// 1. 获取类加载器列表
const loaders = await fetch('/jCat/api/console/allClassLoader').then(r => r.json());
const defaultLoader = loaders.find(l => l.default);

// 2. 打开会话
const session = await fetch(`/jCat/api/console/open?loaderId=${defaultLoader.id}`)
  .then(r => r.json());
const sessionId = session.sessionId;

// 3. 执行代码
const result = await fetch(`/jCat/api/console/eval?sessionId=${sessionId}&code=${encodeURIComponent('1+1')}`)
  .then(r => r.json());
console.log('结果:', result.value); // 2

// 4. 获取对象详情（如果是对象）
if (!result.atomic && result.path) {
  const details = await fetch(`/jCat/api/console/detail?sessionId=${sessionId}&objectPath=${result.path}`)
    .then(r => r.json());
  console.log('对象详情:', details);
}

// 5. 关闭会话
await fetch(`/jCat/api/console/close?sessionId=${sessionId}`);
```

### 7.2 代码补全示例

```javascript
// 监听编辑器光标变化
editor.on('cursorActivity', async () => {
  const cursor = editor.getCursor();
  const line = cursor.line;
  const ch = cursor.ch;
  
  // 获取补全建议
  const completions = await fetch(
    `/jCat/api/console/completion?sessionId=${sessionId}&cursor=${line},${ch}`
  ).then(r => r.json());
  
  // 显示补全列表
  showCompletionList(completions);
});
```

### 7.3 对象树展开示例

```javascript
// 用户点击树节点时
async function loadChildren(node) {
  if (node.children && node.children.length > 0) {
    return; // 已加载
  }
  
  const children = await fetch(
    `/jCat/api/console/detail?sessionId=${sessionId}&objectPath=${node.path}`
  ).then(r => r.json());
  
  node.children = children;
}
```

---

## 8. 性能建议

### 8.1 对象加载优化

对于大对象（如 10000 个元素的 List），建议分页加载：

```javascript
// 首次加载前 20 个元素
const firstPage = await fetch(
  `/jCat/api/console/detail?sessionId=${sessionId}&objectPath=${path}&begin=0&size=20`
).then(r => r.json());

// 加载更多
const nextPage = await fetch(
  `/jCat/api/console/detail?sessionId=${sessionId}&objectPath=${path}&begin=20&size=20`
).then(r => r.json());
```

### 8.2 会话管理

- 单个页面只创建一个会话
- 页面关闭时及时关闭会话
- 避免频繁创建和销毁会话

### 8.3 代码执行

- 避免执行耗时操作（如大循环）
- 避免修改重要对象的状态
- 注意代码执行可能影响目标应用

---

**文档版本:** 1.0  
**最后更新:** 2024-10-26  
**API 稳定性:** 实验性（可能变更）

如有问题，请提交 Issue 或联系维护团队。

