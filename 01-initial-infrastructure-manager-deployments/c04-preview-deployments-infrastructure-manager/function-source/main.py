import functions_framework

@functions_framework.http
def hello_http(request):
    return (
        "Welcome to your first Infrastructure Manager deployed Cloud Run Function!",
        200,
        {"Content-Type": "text/plain"},
    )
