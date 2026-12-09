"""Offline boundary checks: no desktop control, keys, or network required."""
import unittest
from types import SimpleNamespace

import jevcua


def state():
    return {
        "pid": 123, "window_id": 456, "snapshot_id": "s00000001",
        "window_title": "Local test", "tree_markdown": "Connect and an input",
        "elements": [
            {"element_token": "s00000001:0", "enabled": True, "role": "Button", "label": "Connect", "actions": ["invoke"]},
            {"element_token": "s00000001:1", "enabled": True, "role": "Edit", "label": "Name", "actions": ["set_value"]},
            {"element_token": "s00000001:2", "enabled": False, "role": "Button", "label": "Disabled", "actions": ["invoke"]},
            {"element_token": "s00000000:3", "enabled": True, "role": "Button", "label": "Stale", "actions": ["invoke"]},
            {"element_token": "s00000001:4", "enabled": True, "role": "TitleBar", "label": "Title", "actions": ["set_value"]},
        ],
    }


class FakeSession:
    def __init__(self, payload=None):
        self.calls = []
        self.payload = payload or {"structuredContent": {"effect": "confirmed"}, "isError": False}

    async def call_tool(self, name, arguments):
        self.calls.append((name, arguments))
        return SimpleNamespace(model_dump=lambda **_: self.payload)


class FakeClient:
    async def system_one(self, **kwargs):
        return SimpleNamespace(choices={"next_action": SimpleNamespace(choice="run_shell")})


class BridgeTests(unittest.IsolatedAsyncioTestCase):
    def test_controls_must_be_enabled_and_from_current_snapshot(self):
        actions = jevcua.action_space(state(), [])
        clicks = [action for action in actions.values() if action.tool_name == "click"]
        self.assertEqual([a.token for a in clicks], ["s00000001:0"])
        self.assertFalse(any(a.tool_name == "type_text" for a in actions.values()))

    def test_typing_uses_only_explicit_text_and_editable_controls(self):
        actions = jevcua.action_space(state(), ["User's exact text"])
        typing = [a for a in actions.values() if a.tool_name == "type_text"]
        self.assertEqual(len(typing), 1)
        self.assertEqual(typing[0].text, "User's exact text")
        self.assertEqual(typing[0].token, "s00000001:1")

    def test_model_payload_does_not_include_unrelated_snapshot_data(self):
        observed = state()
        observed.update(screenshot="PRIVATE IMAGE", other_apps=["PRIVATE APP"], api_key="SECRET")
        payload = jevcua.model_state(observed, "Press Connect", [])
        self.assertNotIn("PRIVATE", str(payload))
        self.assertNotIn("SECRET", str(payload))

    async def test_arbitrary_model_action_is_rejected(self):
        with self.assertRaisesRegex(RuntimeError, "outside the offered"):
            await jevcua.decide(FakeClient(), state(), "Press Connect", [], [])

    async def test_stale_action_does_not_reach_driver(self):
        session = FakeSession()
        with self.assertRaisesRegex(RuntimeError, "old snapshot"):
            await jevcua.execute(session, state(), jevcua.Action("stale", "click", "s00000000:0"))
        self.assertEqual(session.calls, [])

    async def test_action_targets_only_selected_window(self):
        session = FakeSession()
        await jevcua.execute(session, state(), jevcua.Action("click", "click", "s00000001:0"))
        self.assertEqual(session.calls, [("click", {
            "pid": 123, "window_id": 456, "element_token": "s00000001:0", "delivery_mode": "background",
        })])

    async def test_driver_errors_are_not_success(self):
        session = FakeSession({"isError": True, "content": [{"type": "text", "text": "stale_element_token"}]})
        with self.assertRaisesRegex(RuntimeError, "stale_element_token"):
            await jevcua.tool(session, "click", {})

    async def test_wrong_window_snapshot_is_rejected(self):
        session = FakeSession({"structuredContent": {**state(), "pid": 999}})
        with self.assertRaisesRegex(RuntimeError, "different window"):
            await jevcua.snapshot(session, 123, 456)


if __name__ == "__main__":
    unittest.main()
