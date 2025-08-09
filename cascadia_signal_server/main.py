from __future__ import annotations

import asyncio
from websockets.asyncio.server import serve, Connection
import json
from dataclasses import dataclass, is_dataclass, fields, asdict
from dacite import from_dict
import logging
import traceback
import string
import random
from pprint import pprint
import uuid

ADDRESS = "localhost"
PORT = 1998
sentinel = object()

logging.basicConfig(
    format="%(message)s",
    level=logging.DEBUG,
)

@dataclass
class JoinLobby:
    lobby_code : str

@dataclass
class Lobby:
    host_id : int
    lobby_code: str
    users: list[User]
    server : DedicatedServer
    current_turn : int = 0
    
    def get_user_ids(self) -> list[str]:
        out = []
        for user in self.users:
            out.append(user.user_id)
        return out

    def is_in_lobby(self, user_id: str) -> bool:
        for user in self.get_user_ids():
            if user == user_id:
                return True
        return False
    
    def get_connections(self) -> list[ConnectionWrapper]:
        out = []
        for user_id in self.get_user_ids():
            out.append(self.server.clients[user_id])
        return out

    async def do_turn(self):
        await self.get_connections()[self.current_turn].send_message({
            "action": "notification",
            "notification": "TURN_STARTED",
        })
        self.current_turn = (self.current_turn + 1) % len(self.users)

    async def remove_user(self, user_id: str) -> bool:
        user = self.server.users.get(user_id)

        for connection in self.get_connections():
            await connection.send_message({
                "action": "notification",
                "notification": "USER_LEFT_LOBBY",
                "user": user
            })


        self.users.remove(user)
        if len(self.users) == 0:
            self.server.lobbies.remove(self)

    async def add_user(self, user_id : str) -> bool:
        user = self.server.users.get(user_id)
        
        for connection in self.get_connections():
            await connection.send_message({
                "action": "notification",
                "notification": "USER_JOINED_LOBBY",
                "user_id": user.user_id,
                "user_name": user.user_name,
                "user": user
            })
        self.users.append(user)

@dataclass
class UnregisterClient:
    user_id: int

@dataclass
class User:
    user_id: str
    user_name: str

@dataclass
class RegisterUser:
    user_name: str

def is_jsonable(x):
    try:
        json.dumps(x)
        return True
    except:
        return False
    
def clean(data):
    if isinstance(data, dict):
        out = {}
        for k,v in data.items():
            out[k] = clean(v)
        return out
    elif isinstance(data, list):
        out = []
        for v in data:
            out.append(clean(v))
        return out
    elif isinstance(data, uuid.UUID):
        return str(data)
    elif is_dataclass(data):
        out = {}
        for field in fields(data):
            k = field.name
            v = getattr(data, k)
            out[k] = clean(v)
        return out
    elif not is_jsonable(data):
        return ""
    else:
        return data


class ConnectionWrapper:
    def __init__(self, connection : Connection) -> None:
        self.connection = connection

    def get_id(self):
        return self.connection.id
    
    async def send_message(self, data):
        await self._send_notification(data)

    async def send_notification(self, notification, message="", success=sentinel):
        data = {
            "action": "notification",
            "notification": notification,
            "message": message
        }

        if success != sentinel:
            data["success"] = success

        await self._send_notification(data)

    async def _send_notification(self, data):
        clean_data = json.dumps(clean(data))
        await self.connection.send(clean_data)

class DedicatedServer:
    def __init__(self) -> None:
        self.clients : dict[str, ConnectionWrapper] = {}
        self.lobbies : list[Lobby] = []
        self.users : dict[str, User] = {}

    def get_lobby_by_uuid(self, guid) -> Lobby:
        for lobby in self.lobbies:
            for wrapper in lobby.get_connections():
                if wrapper.connection.id == guid:
                    return lobby
        return None
    
    def get_lobby_by_code(self, lobby_code: str) -> Lobby:
        for lobby in self.lobbies:
            if lobby.lobby_code == lobby_code:
                return lobby
        return None

    def get_lobby_by_user(self, user_id: int) -> Lobby:
        for lobby in self.lobbies:
            if lobby.is_in_lobby(user_id):
                return lobby
        return None

    def is_in_lobby(self, user_id: str) -> bool:
        for lobby in self.lobbies:
            if lobby.is_in_lobby(user_id):
                return True
        return False

    def exists_lobby(self, lobby_code : str) -> bool:
        for lobby in self.lobbies:
            if lobby.lobby_code == lobby_code:
                return True
        return False

    async def handler(self, websocket):
        async for message in websocket:
            try:
                await self.handle_message(json.loads(message), ConnectionWrapper(websocket))
            except Exception as e:
                print(traceback.format_exc())

    async def handle_message(self, message, websocket):
        action = message.get('action', 'no_action')

        if action == "register_client":
            await self.register_client(message, websocket)
        if action == "create_lobby":
            await self.create_lobby(message, websocket)
        if action == "start_lobby":
            await self.start_lobby(message, websocket)
        if action == "join_lobby":
            await self.join_lobby(message, websocket)
        if action == "leave_lobby":
            await self.leave_lobby(message, websocket)
        if action == "game_action":
            await self.game_action(message, websocket)
        if action == "end_turn":
            await self.end_turn(message, websocket)

    async def game_action(self, message, connection : ConnectionWrapper):
        """
        Called by a client to reflect a game action to other clients in the lobby.
        """
        lobby = self.get_lobby_by_uuid(connection.connection.id)
        reply = message
        reply['client_id'] = connection.connection.id

        for connection in lobby.get_connections():
            await connection.send_message(reply)

    async def register_client(self, message, connection : ConnectionWrapper):
        """
        Called when a client first connects.
        """
        register_user : RegisterUser = from_dict(data_class=RegisterUser, data=message)
        user_id = connection.get_id()
        user = User(user_id, register_user.user_name)

        if self.exists_client(user_id):
            print(f"Client registration failed")

            await connection.send_notification(
                "REGISTER_CLIENT_RESPONSE",
                "Client already exists",
                success=False
            )
            return

        self.clients[user_id] = connection
        self.users[user_id] = user

        print(f"Client registered: {str(user)}")

        await connection.send_message({
            "action": "notification",
            "notification": "REGISTER_CLIENT_RESPONSE",
            "success": True,
            "user_id": user_id
        })

    def exists_client(self, user_id: str) -> bool:
        return user_id in self.clients

    async def unregister_client(self, message, websocket):
        """
        Called when a client quits, and wants to be cleaned up from existing lobbies and games.
        """
        data : UnregisterClient = from_dict(data_class=UnregisterClient, data=message)

    async def end_turn(self, message: str, connection: ConnectionWrapper):
        user_id = connection.get_id()
        lobby : Lobby = self.get_lobby_by_uuid(user_id)

        lobby.do_turn()


    async def leave_lobby(self, message: str, connection: ConnectionWrapper):
        user_id = connection.get_id()

        if not self.exists_client(user_id):
            await connection.send_notification(
                "LEAVE_LOBBY_RESPONSE",
                "Client is not logged in",
                success=False
            )


        lobby : Lobby = self.get_lobby_by_uuid(user_id)

        if not lobby:
            await connection.send_notification(
                "LEAVE_LOBBY_RESPONSE",
                "User is not in a lobby.",
                success=False
            )
            return
        

        await connection.send_notification(
            "LEAVE_LOBBY_RESPONSE",
            "",
            success=True
        )

        await lobby.remove_user(user_id)


    async def join_lobby(self, message : str, connection: ConnectionWrapper):
        data : JoinLobby = from_dict(data_class=JoinLobby, data=message)

        user_id = connection.get_id()

        if not self.exists_client(user_id):
            await connection.send_notification(
                "JOIN_LOBBY_RESPONSE",
                "Client is not logged in.",
                success=False
            )
            return

        if not self.exists_lobby(data.lobby_code):
            await connection.send_notification(
                "JOIN_LOBBY_RESPONSE",
                "Lobby does not exist",
                success=False
            )
            return
        
        if self.is_in_lobby(user_id):
            await connection.send_notification(
                "JOIN_LOBBY_RESPONSE",
                "This client is already in a lobby.",
                success=False
            )
            return

        lobby : Lobby = self.get_lobby_by_code(data.lobby_code)

        await connection.send_message({
            "action": "notification",
            "notification": "JOIN_LOBBY_RESPONSE",
            "current_users": lobby.users
        })

        await lobby.add_user(user_id)

    async def start_lobby(self, message: str, connection : ConnectionWrapper):
        lobby = self.get_lobby_by_uuid(connection.connection.id)

        if not lobby:
            return
        
        seed = random.randint(0, 100000)
        for connection in lobby.get_connections():
            await connection.send_message({
                "action": "notification",
                "notification": "LOBBY_STARTED",
                "seed": seed,
                "ordered_users": lobby.users
            })

        await lobby.do_turn()


    async def create_lobby(self, message: str, connection : ConnectionWrapper):
        user_id = connection.get_id()

        if self.is_in_lobby(user_id):
            await connection.send_notification(
                "CREATE_LOBBY_RESPONSE",
                "User is already in a lobby.",
                success=False
            )
            return
        
        lobby_code = ''.join(random.choices(string.ascii_lowercase, k=4))

        self.lobbies.append(Lobby(self.users[user_id].user_id, lobby_code, [self.users[user_id]], self))

        await connection.send_message({
            "action": "notification",
            "notification": "CREATE_LOBBY_RESPONSE",
            "success": True,
            "lobby_code": lobby_code
        })

async def main():
    server = DedicatedServer()
    server.lobbies.append(Lobby(0, "test", [], server))


    async with serve(server.handler, ADDRESS, PORT):
        await asyncio.get_running_loop().create_future()


if __name__ == "__main__":
    asyncio.run(main())
