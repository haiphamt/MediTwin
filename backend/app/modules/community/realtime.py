"""WebSocket fan-out for one API process; HTTP remains the durable source of truth."""
import asyncio
from collections import defaultdict

from fastapi import HTTPException
from fastapi.encoders import jsonable_encoder

from app.modules.community.auth import identity_from_connection, open_session
from app.modules.community.service import CommunityService


SEND_TIMEOUT_SECONDS = 2.0
CLOSE_TIMEOUT_SECONDS = 0.1


class CommunityConnections:
    def __init__(self):
        # ponytail: one-process fan-out; use Redis pub/sub before multiple workers.
        self.connections = defaultdict(set)

    def add(self, user_id, websocket):
        self.connections[user_id].add(websocket)

    def remove(self, user_id, websocket):
        self.connections[user_id].discard(websocket)
        if not self.connections[user_id]:
            self.connections.pop(user_id, None)

    async def publish(self, conversation_id, event):
        # Recheck membership and verification on every delivery, including after suspension.
        recipients = []
        for user_id, sockets in list(self.connections.items()):
            with open_session(user_id) as db:
                try:
                    CommunityService(db).get_conversation(conversation_id)
                except HTTPException:
                    continue
            recipients.extend((user_id, websocket) for websocket in list(sockets))
        payload = jsonable_encoder(event)
        await asyncio.gather(*(self._deliver(user_id, websocket, payload)
                               for user_id, websocket in recipients))

    async def _deliver(self, user_id, websocket, payload):
        try:
            if getattr(getattr(websocket, "state", None), "access_token", None):
                identity_from_connection(websocket)
            await asyncio.wait_for(websocket.send_json(payload), SEND_TIMEOUT_SECONDS)
        except Exception:
            self.remove(user_id, websocket)
            try:
                await asyncio.wait_for(websocket.close(code=1001), CLOSE_TIMEOUT_SECONDS)
            except Exception:
                pass


connections = CommunityConnections()
