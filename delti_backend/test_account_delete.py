"""Focused unit test for DELETE /auth/account.

It uses Flask's test client and replaces Supabase/JWT helpers with fakes;
no real database rows are created or deleted.
"""

from werkzeug.security import generate_password_hash

import app as backend


class _FakeTable:
    def __init__(self, name, supabase):
        self.name = name
        self.supabase = supabase

    def delete(self):
        self.supabase.deleted.append((self.name, 'delete'))
        return self

    def eq(self, column, value):
        self.supabase.deleted[-1] = (self.supabase.deleted[-1][0], f"delete:{column}:{value}")
        return self

    def execute(self):
        class Result:
            data = []
        return Result()


class _FakeSupabase:
    def __init__(self):
        self.deleted = []

    def table(self, name):
        return _FakeTable(name, self)


def test_delete_account_rejects_wrong_password():
    backend.supabase = _FakeSupabase()
    backend.get_auth_user = lambda required=True: (
        {
            'id': 'user-1',
            'email': 'test@example.com',
            'role': 'client',
            'password_hash': generate_password_hash('correct-password'),
        },
        None,
    )

    client = backend.app.test_client()
    response = client.delete('/auth/account', json={'password': 'wrong-password'})

    assert response.status_code == 400
    assert 'incorrect' in response.get_json()['message'].lower()


def test_delete_account_deletes_client_dependencies_and_user():
    fake = _FakeSupabase()
    backend.supabase = fake
    backend.get_auth_user = lambda required=True: (
        {
            'id': 'user-1',
            'email': 'test@example.com',
            'role': 'client',
            'password_hash': generate_password_hash('correct-password'),
        },
        None,
    )

    client = backend.app.test_client()
    response = client.delete('/auth/account', json={'password': 'correct-password'})

    assert response.status_code == 200
    assert response.get_json()['message'] == 'Account deleted successfully'
    deleted_names = [name for name, _ in fake.deleted]
    assert 'tickets' in deleted_names
    assert 'pending_verifications' in deleted_names
    assert 'users' in deleted_names
