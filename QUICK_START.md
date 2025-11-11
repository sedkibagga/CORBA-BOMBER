# BomberMan CORBA - Quick Start Guide

## Prerequisites

- Java JDK 1.8 (installed at: C:\Program Files\Java\jdk1.8.0_202)
- Maven (for building)
- Windows OS

## Step-by-Step Instructions

### 1. Build the Project

```powershell
cd "C:\Users\adem_\OneDrive\Bureau\tp corba\bomber-man"
$env:JAVA_HOME = "C:\Program Files\Java\jdk1.8.0_202"
$env:PATH = "$env:JAVA_HOME\bin;$env:PATH"
mvn clean package -DskipTests
```

### 2. Start the CORBA Naming Service

**Open a NEW command prompt window** and run:

```
start-naming-service.bat
```

Keep this window open - it must run continuously.

### 3. Start the Server

**Open a NEW command prompt window** and run:

```
start-server.bat
```

- Select "mainServer" when the game menu appears
- Keep this window open

### 4. Start Client(s)

**For each player, open a NEW command prompt window** and run:

```
start-client.bat
```

- Select "mainClient" when the game menu appears
- You can start multiple clients for multiplayer

## Game Controls

- **Arrow Keys**: Move your bomber
- **Space**: Drop a bomb
- **Objective**: Destroy other players while avoiding explosions!

## Troubleshooting

### "Cannot find symbol: package BomberManCorba"

Run the IDL compiler:

```powershell
& "C:\Program Files\Java\jdk1.8.0_202\bin\idlj.exe" -fall -td src\main\java idl\BomberMan.idl
mvn compile
```

### "Cannot resolve NameService"

- Make sure the Naming Service is running (step 2)
- Check that port 1050 is not blocked by firewall

### "Server not found"

- Make sure you started the Naming Service first
- Then start the Server
- Finally start the Client(s)

### Connection Issues

- All components must use the same port (1050)
- Server and client must be on same machine or update serverAddress in code

## Architecture

- **Naming Service**: Registry where server registers itself
- **Server**: Hosts the game, manages state, broadcasts updates
- **Client**: Connects to server, sends actions, receives updates

## Important Notes

1. Start components in order: Naming Service → Server → Client(s)
2. Keep all windows open during gameplay
3. Server handles game logic, clients only display and send input
4. Multiple clients can connect to the same server for multiplayer

## What's Happening Behind the Scenes

**When you start the Naming Service:**

- CORBA naming registry starts on port 1050
- Waits for server to register

**When you start the Server:**

- Creates ServerCorba servant
- Registers with Naming Service as "ServerCorba"
- Initializes game maze
- Waits for clients to connect

**When you start a Client:**

- Creates ClientCorba servant for callbacks
- Looks up "ServerCorba" in Naming Service
- Calls connect() to join game
- Receives player ID and maze configuration
- Starts listening for game state updates

**During Gameplay:**

- Client sends movement commands to server via CORBA
- Server updates game state
- Server broadcasts state to all clients via CORBA callbacks
- Clients update their display

Enjoy the game! 🎮💣
