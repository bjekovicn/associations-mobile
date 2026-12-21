# Associations

A mobile word association game developed in **Flutter**. The player guesses words based on associative terms, choosing categories (history, geography, sport...) and round duration.
The application is designed to work completely **offline** (local database) but also supports synchronization with a server.

## Architecture

![How the app is put together](docs/architecture.svg)

The picture is drawn from the code (`python3 guidelines/tool/make_architecture.py`).
The rules behind it are in [`guidelines/`](guidelines/ARCHITECTURE.md).
