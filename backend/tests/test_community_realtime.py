"""Backpressured sockets must not hold committed HTTP mutations open."""
import asyncio
from contextlib import nullcontext

from fastapi import HTTPException

from app.modules.community import realtime


def test_fanout_delivers_concurrently_and_cancels_stalled_send_and_close(monkeypatch):
    monkeypatch.setattr(realtime, "SEND_TIMEOUT_SECONDS", 0.02)
    monkeypatch.setattr(realtime, "CLOSE_TIMEOUT_SECONDS", 0.01)
    monkeypatch.setattr(realtime, "open_session", lambda user_id: nullcontext(user_id))

    class Service:
        def __init__(self, user_id):
            self.user_id = user_id

        def get_conversation(self, conversation_id):
            assert conversation_id == "conversation"
            if self.user_id == "outsider":
                raise HTTPException(404)

    monkeypatch.setattr(realtime, "CommunityService", Service)

    async def check():
        class Socket:
            def __init__(self, stalled=False):
                self.stalled = stalled
                self.delivered = asyncio.Event()
                self.send_cancelled = False
                self.close_started = False
                self.close_cancelled = False
                self.event = None

            async def send_json(self, event):
                if self.stalled:
                    try:
                        await asyncio.Event().wait()
                    finally:
                        self.send_cancelled = True
                self.event = event
                self.delivered.set()

            async def close(self, code):
                assert code == 1001
                self.close_started = True
                try:
                    await asyncio.Event().wait()
                finally:
                    self.close_cancelled = True

        fanout = realtime.CommunityConnections()
        slow = [Socket(stalled=True) for _ in range(4)]
        healthy, outsider = Socket(), Socket()
        for index, socket in enumerate(slow):
            fanout.add(f"slow-{index}", socket)
        fanout.add("doctor", healthy)
        fanout.add("outsider", outsider)
        current_task = asyncio.current_task()
        publish = asyncio.create_task(fanout.publish("conversation", {"type": "message.created"}))
        # Healthy delivery occurs while the stalled sends are still waiting.
        await asyncio.wait_for(healthy.delivered.wait(), timeout=0.1)
        assert not publish.done()
        assert all(not socket.send_cancelled for socket in slow)
        await asyncio.wait_for(publish, timeout=0.15)
        assert healthy.event == {"type": "message.created"}
        assert not outsider.delivered.is_set()
        assert all(socket.send_cancelled and socket.close_started and socket.close_cancelled for socket in slow)
        assert set(fanout.connections) == {"doctor", "outsider"}
        assert asyncio.all_tasks() == {current_task}

    asyncio.run(check())
