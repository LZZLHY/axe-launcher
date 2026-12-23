// 对每个分段、元数据和重定向请求保留调用方已校验的真实 URL。
#include "relay.h"
namespace download {
RelayRequestPlan relayPrepareRequest(const std::string&, const std::string& url, bool, bool, bool) {
    RelayRequestPlan plan;
    plan.url = url;
    return plan;
}
bool relaySubmitRequest(const RelayRequestPlan& plan, const std::function<bool()>& submit) {
    return !plan.url.empty() && !plan.via_relay && plan.headers.empty() && submit && submit();
}
void relayNoteFailure(int) {}
void relayNoteSuccess() {}
}
