function handler(event) {
    var request = event.request;
    var uri = request.uri;

    // If someone requests /demo (without a trailing slash or file)
    if (uri === "/demo") {
        request.uri = "/demo/index.html";
    }

    // If someone requests /demo/ (with trailing slash)
    if (uri === "/demo/") {
        request.uri = "/demo/index.html";
    }

    return request;
}
