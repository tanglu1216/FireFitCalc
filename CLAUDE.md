# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

JCat is a Java developer console similar to Chrome DevTools, allowing execution of arbitrary Java/Groovy code in a running JVM. It uses JavaAgent technology to inject a web management console into a target JVM process and executes Groovy scripts with full access to the application's runtime state.

## Build Commands

### Backend (Gradle)

```bash
# Build entire project
./gradlew build

# Build specific modules
./gradlew :jCat-agent:shadowJar      # Build agent with all dependencies
./gradlew :jcat-boot:build           # Build bootstrap loader
./gradlew :agent-adapter:build       # Build interceptor adapter

# Build complete product (recommended)
./gradlew buildProduct               # Creates build/jcat-boot.jar and build/lib/jCat-agent.jar

# Run tests
./gradlew test

# Clean build artifacts
./gradlew clean
```

### Frontend (Yarn/npm)

```bash
cd JCat-web

# Install dependencies
yarn install

# Start development server on port 8081
yarn serve

# Build for production (output to dist/)
yarn build

# Lint code
yarn lint
```

## Project Architecture

### Module Structure

```
jCat/
├── agent-adapter/       # Bootstrap classloader adapter (minimal interface)
├── jcat-boot/           # Attach loader (attaches agent to target JVM)
├── jCat-agent/          # Core agent (HTTP server, Groovy execution, services)
├── JCat-web/            # Vue.js frontend (CodeMirror editor, object explorer)
└── test-spring/         # Test Spring Boot application for development
```

### Key Architectural Concepts

#### 1. Multi-ClassLoader Design

- **JCatLoader**: Custom URLClassLoader with ExtClassLoader as parent (skips AppClassLoader to avoid dependency conflicts)
- **GroovyConsoleLoader**: Dual delegation - first tries target app's ClassLoader (for business classes), then delegates to JCatLoader (for Groovy/Agent classes)
- **agent-adapter**: Loaded via Bootstrap ClassLoader (`-Xbootclasspath/a`) to enable cross-classloader communication

#### 2. Execution Flow

1. User selects target JVM process via `jcat-boot.jar`
2. Bootstrap agent attaches to target JVM using Java Attach API
3. Agent starts embedded HTTP server (default port 3426)
4. Web UI connects and user selects ClassLoader
5. Creates GroovyShell with selected ClassLoader
6. User executes Groovy code with full access to application state

#### 3. Object Path System

Objects are represented by memory addresses in 36-base encoding. Path format: `/{objectHash}/{fieldOffset}/{arrayIndex*10}/...`

- Field access: Uses sun.misc.Unsafe with field offsets
- Array access: Index multiplied by 10 to differentiate from field offsets
- Enables deep object traversal without keeping references

#### 4. Session Management

- Each console session has its own GroovyShell instance
- Variables persist across executions within a session
- Result objects auto-saved as `$xxx` variables (36-base hash)
- Sessions cleaned up on timeout or explicit close

## Core Components

### Backend Services

- **Agent.java**: Entry point, initializes HTTP server and services
- **ConsoleService.java**: Handles code execution, object inspection, completion
- **ResourceExplorerService.java**: ClassLoader and resource browsing
- **DefaultHttpServer.java**: Lightweight embedded HTTP server using com.sun.net.httpserver
- **ConsoleScript.java**: Base class for user Groovy scripts, provides `get()` helper method
- **GroovyConsoleLoader.java**: Custom classloader for Groovy script compilation

### Frontend Components

- **Console.vue**: Main console UI with CodeMirror editor
- **ResourceExplorer.vue**: Tree view for ClassLoaders and resources
- **GroovySyntax.js**: Groovy syntax highlighting and language service
- **Example.js**: Code snippet templates

### Utilities

- **UnsafeUtil.java**: Direct memory access for deep object inspection
- **ClassUtil.java**: ClassLoader manipulation, VmTool integration
- **JadUtil.java**: Class decompilation using jd-core

## Development Workflow

### Running Development Environment

1. Start test application:
   ```bash
   ./gradlew :test-spring:bootRun
   ```

2. Build agent and boot:
   ```bash
   ./gradlew :jCat-agent:shadowJar
   ./gradlew :jcat-boot:build
   ```

3. Attach to test app:
   ```bash
   java -Dagent.path=jCat-agent/build/libs/jCat-agent-0.1-SNAPSHOT-all.jar \
        -jar jcat-boot/build/libs/jcat-boot-0.1-SNAPSHOT.jar
   # Select test-spring process when prompted
   ```

4. Start frontend dev server:
   ```bash
   cd JCat-web && yarn serve
   # Access http://localhost:8081 (proxies API to port 3426)
   ```

## Important Patterns

### Adding New API Endpoints

1. Add method to service class (e.g., ConsoleService)
2. Register in service constructor: `httpServer.registeGet("/path", this::method)`
3. Method signature: `public Object methodName(Map<String, String> params)`
4. Frontend: Add API call to `JCat-web/src/api/index.js`

### Adding Groovy Helper Methods

Add methods to `ConsoleScript.java` - they become directly available in user scripts:

```java
public abstract class ConsoleScript extends Script {
    public Object[] get(Class<?> cla, Integer limit) {
        // Gets instances of a class from heap
    }
}
```

### Working with ClassLoaders

- Use `Agent.instrumentation.getAllLoadedClasses()` to enumerate classes
- Filter out Groovy internal loaders (InnerLoader, CallSiteClassLoader)
- JCat classes are isolated in JCatLoader to prevent conflicts

## Configuration

### Agent Configuration

Passed as key=value pairs to agent:
- `port`: HTTP server port (default: auto-assigned)
- `debug`: Enable debug logging

### Frontend Proxy (vue.config.js)

```javascript
devServer: {
  port: 8081,
  proxy: {
    '/jCat/api': {
      target: 'http://localhost:3426',
      changeOrigin: true
    }
  }
}
```

## Testing

- **Java tests**: JUnit 4, run with `./gradlew test`
- **Integration tests**: Manual testing with test-spring application
- **Frontend**: Manual testing checklist in 开发指南.md

## Build Outputs

- `jcat-boot.jar`: ~50KB, attaches to target JVM
- `jCat-agent-xxx-all.jar`: ~25MB fat JAR with Groovy, Jackson, Arthas VmTool, jd-core
- Frontend builds into `JCat-web/dist/` and is embedded in agent JAR at `web/`

## Key Dependencies

- **Groovy 3.0.21**: Script execution engine
- **Arthas VmTool 3.7.2**: Heap instance enumeration
- **Jackson 2.15.2**: JSON serialization
- **jd-core 1.1.4**: Java decompilation
- **Vue 2.6.14 + Vuetify 2.6.4**: Frontend UI framework
- **CodeMirror 5.65.2**: Code editor

## Code Standards

- Java: JDK 8 compatible, use Lombok for boilerplate
- Frontend: Vue 2 Options API, ES6+
- Naming: PascalCase for classes, camelCase for methods/variables
- Logging: Use java.util.logging.Logger (avoid System.out/err)

## Windows-Specific Notes

- Use PowerShell scripts (`build.ps1`, `setup-gradle-env.bat`)
- Ensure `JAVA_HOME` points to JDK 8+ with tools.jar
- Use `.\gradlew.bat` instead of `./gradlew` if wrapper is set up

## Security Considerations

**WARNING**: JCat allows arbitrary code execution and full memory access. Only use in development/debugging environments.

- No authentication/authorization (by design for dev tool)
- Binds to localhost only
- Can execute any Java code including system commands
- Can read/modify any object in heap
- Can redefine classes via Instrumentation
