// 复用下载器的请求计划结构。没有可修改的网关配置或认证头入口。
#pragma once
#include <cstdint>
#include <functional>
#include <string>
#include <vector>
namespace download {
struct RelayRequestPlan {
    std::string url;
    std::vector<std::string> headers;
    uint64_t generation = 0;
    bool via_relay = false;
    bool fallback = false;
};
RelayRequestPlan relayPrepareRequest(const std::string&, const std::string& url,
                                    bool, bool = true, bool = false);
bool relaySubmitRequest(const RelayRequestPlan&, const std::function<bool()>& submit);
void relayNoteFailure(int status);
void relayNoteSuccess();
}
