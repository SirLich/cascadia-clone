# Cascadia Signal Server

This folder contains a signalling server using python websockets. It handles lobbies, and ferrying game actions between clients connected to the same game. The idea is that a single instance of this server can be left running on some VPS, and it can handle many games at once.

Technologies tested as well:
- Python + UDP
- JS + Websockets
- WebRTC
- Hole punching for P2P
- GDScript based dedicated servers

## Running

- `python -m venv venv`
- `./venv/Scripts/activate`
- `pip install -r requirements.txt`

Once running, you can open the Godot project and play in editor to test out the multiplayer features.
