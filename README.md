# Associations

A mobile word association game developed in **Flutter**. The player guesses words based on associative terms, choosing categories (history, geography, sport...) and round duration.
The application is designed to work completely **offline** (local database) but also supports synchronization with a server.

## Architecture

The application is modular and follows **Clean Architecture** principles. It is divided into three clear layers (sections):

1.  **UI** (`lib/ui`) — Screens, widgets, and BLoC (state).
2.  **App** (`lib/app`) — Business logic and data, divided by features.
3.  **Core** (`lib/core`) — Shared infrastructure (database, network, configuration).

### 1. Conceptual Data Flow

This diagram shows how data travels through the application — from user action to data sources.

```mermaid
graph LR
    %% Styles
    classDef ui fill:#e3f2fd,stroke:#1e88e5,stroke-width:2px,color:black;
    classDef logic fill:#fff9c4,stroke:#fbc02d,stroke-width:2px,color:black;
    classDef data fill:#e8f5e9,stroke:#2e7d32,stroke-width:2px,color:black;

    User((User))

    subgraph Presentation ["📱 Presentation"]
        direction TB
        UI_Screens["Screens (UI)"]:::ui
        Bloc["BLoC (State)"]:::ui
    end

    subgraph DomainData ["💎 Domain & Data"]
        direction TB
        Repo["Repository"]:::logic
        Sources["Data Sources"]:::data
    end

    subgraph External ["☁️ External World"]
        direction TB
        DB[(Local DB)]:::data
        API[(REST API)]:::data
    end

    User -->|Tap / Tilt| UI_Screens
    UI_Screens <-->|Event / State| Bloc
    Bloc <-->|Request| Repo
    Repo <-->|Read / Write| Sources
    Sources <-->|Sync| DB
    Sources <-->|HTTP| API
```

### 2. Detailed Layered Architecture

This diagram illustrates the code organization with the App Layer on top, UI Layer below, and Core Layer on the right.

```mermaid
flowchart TB

%% Styles
classDef ui fill:#e3f2fd,stroke:#1565c0,stroke-width:2px,color:black;
classDef app fill:#e8f5e9,stroke:#2e7d32,stroke-width:2px,color:black;
classDef core fill:#fff3e0,stroke:#ef6c00,stroke-width:2px,color:black;
classDef inner fill:#ffffff,stroke:#999,stroke-dasharray:5 5,color:black;

%% ================= UI =================
subgraph UI_Layer["UI LAYER — Presentation"]
direction LR

subgraph Settings["Settings Feature"]
direction TB
S_Scr[Screens]:::inner
S_Wid[Widgets]:::inner
S_State[State]:::inner
end

subgraph Home["Home Feature"]
direction TB
H_Scr[Screens]:::inner
H_Wid[Widgets]:::inner
H_State[BLoC / State]:::inner
end

subgraph Game["Game Feature"]
direction TB
G_Scr[Screens]:::inner
G_Wid[Widgets]:::inner
G_State[BLoC / State]:::inner
end

end

%% ================= APP =================
subgraph App_Layer["APP LAYER — Business Logic"]
direction LR

subgraph Categories["Categories Module"]
direction TB
Cat_Ent[Entity]:::inner
Cat_Repo[Repository Interface]:::inner
Cat_Impl[Repository Impl]:::inner
Cat_Src[Data Sources]:::inner
end

subgraph Associations["Associations Module"]
direction TB
Assoc_Ent[Entity]:::inner
Assoc_Repo[Repository Interface]:::inner
Assoc_Impl[Repository Impl]:::inner
Assoc_Src[Data Sources]:::inner
end

end

%% ================= CORE =================
subgraph Core_Layer["CORE LAYER — Infrastructure"]
direction LR

DI["Dependency Injection\n(GetIt + Injectable)"]:::core
Storage["Storage\n(ObjectBox + Prefs)"]:::core
Network["Network\n(Dio + Retrofit)"]:::core
Firebase["Firebase"]:::core
Audio["Audio Service"]:::core

end

%% ================= CONNECTIONS =================

%% UI -> APP (conceptual)
S_State --> Cat_Repo
H_State --> Cat_Repo
G_State --> Assoc_Repo

%% APP -> CORE
Cat_Src --> Storage
Cat_Src --> Network
Assoc_Src --> Storage
Assoc_Src --> Network
Assoc_Src --> Firebase

%% UI -> CORE
G_Scr --> Audio

%% DI
S_State -.-> DI
H_State -.-> DI
G_State -.-> DI

%% Classes
class Settings,Home,Game ui
class Categories,Associations app
```

### Module Description

| Section  | Module         | Description                                                  |
| :------- | :------------- | :----------------------------------------------------------- |
| **UI**   | `home`         | Initial screen for category selection and game settings.     |
|          | `game`         | Main game screen, timer, answering logic, and results.       |
|          | `settings`     | Language, sound, and controls (tap/tilt) settings.           |
| **App**  | `categories`   | Category management (fetching, caching).                     |
|          | `associations` | Association management, answer history, and error reporting. |
| **Core** | `storage`      | ObjectBox database for offline work and SharedPreferences.   |
|          | `network`      | Communication with backend API.                              |
|          | `config`       | Dependency Injection (GetIt) and application configuration.  |
