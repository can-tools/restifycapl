// Test double for HttpTransport whose Perform throws; never opens a socket.
#pragma once

#include <atomic>
#include <functional>
#include <utility>

#include "http/http-client.h"

class ThrowingTransport : public HttpTransport {
 public:
  explicit ThrowingTransport(std::function<void(HttpResponse&)> thrower) : thrower_(std::move(thrower)) {}

  Status Perform(const HttpRequest&, HttpResponse& response) override {
    ++callCount_;
    thrower_(response);
    return Status::Ok;
  }

  int CallCount() const { return callCount_.load(); }

 private:
  std::function<void(HttpResponse&)> thrower_;
  std::atomic<int> callCount_{0};
};
