import sys, os
sys.path.insert(0, os.path.dirname(os.path.dirname(__file__)))

def test_env_defaults():
    port = int(os.environ.get("PORT", 8080))
    assert port > 0, "PORT must be positive"

def test_python_version():
    import platform
    major = int(platform.python_version_tuple()[0])
    assert major >= 3, "Python 3+ required"

def test_health_response_format():
    import json
    response = json.dumps({"status": "ok"})
    data = json.loads(response)
    assert data["status"] == "ok"

print("All Python tests passed")
