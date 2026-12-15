from types import SimpleNamespace

import pytest

import app as backend


class _FakeTable:
    def __init__(self, supabase):
        self.supabase = supabase

    def update(self, values):
        self.supabase.updates = values
        return self

    def eq(self, column, value):
        self.supabase.service_id = value
        return self

    def execute(self):
        return SimpleNamespace(
            data=[{"id": self.supabase.service_id, **self.supabase.updates}]
        )


class _FakeSupabase:
    def __init__(self):
        self.updates = {}
        self.service_id = ""

    def table(self, name):
        assert name == "services"
        return _FakeTable(self)


@pytest.mark.parametrize(
    "payload",
    [
        {
            "isOpen": False,
            "isQueueActive": False,
            "openCounters": 2,
            "allowWalkIns": False,
            "opensAt": "08:30",
            "closesAt": "16:30",
            "avgServiceMinutes": 7,
        },
        {
            "is_open": False,
            "is_queue_active": False,
            "open_counters": 2,
            "allow_walk_ins": False,
            "opens_at": "08:30",
            "closes_at": "16:30",
            "avg_service_minutes": 7,
        },
    ],
)
def test_provider_queue_settings_accepts_camel_and_snake_case(
    monkeypatch, payload
):
    fake_supabase = _FakeSupabase()
    monkeypatch.setattr(backend, "supabase", fake_supabase)
    monkeypatch.setattr(
        backend,
        "get_auth_user",
        lambda required=True: ({"id": "provider-1", "role": "provider"}, None),
    )
    monkeypatch.setattr(
        backend,
        "_require_service_owner_or_provider",
        lambda service_id, current: ({"id": service_id}, None),
    )
    monkeypatch.setattr(backend, "_sync_queue_and_notify", lambda service_id: None)
    monkeypatch.setattr(backend, "_fetch_service_by_id", lambda service_id: None)
    monkeypatch.setattr(backend, "serialize_service", lambda service: service)

    response = backend.app.test_client().patch(
        "/services/service-1/queue/settings",
        json=payload,
    )

    assert response.status_code == 200
    assert fake_supabase.updates == {
        "is_open": False,
        "is_queue_active": False,
        "open_counters": 2,
        "allow_walk_ins": False,
        "opens_at": "08:30",
        "closes_at": "16:30",
        "avg_service_minutes": 7,
    }
