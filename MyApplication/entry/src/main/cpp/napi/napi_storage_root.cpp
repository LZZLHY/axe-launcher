// 斧头启动器在所有进程启动前固定应用私有文件根。失败会阻止依赖该根的文件操作。
#include "napi_storage_root.h"
#include "../jvm/update_install_lease.h"
#include <string>

namespace amcl::napi {
namespace {
std::string ReadArgument(napi_env env, napi_value value) {
    size_t length = 0;
    if (napi_get_value_string_utf8(env, value, nullptr, 0, &length) != napi_ok || length == 0 || length > 65536) return {};
    std::string text(length + 1, '\0');
    napi_get_value_string_utf8(env, value, text.data(), text.size(), &length);
    text.resize(length);
    if (text.find('\0') != std::string::npos) return {};
    return text;
}


napi_value ConfigureRoot(napi_env env, napi_callback_info info) {
    size_t argc = 1; napi_value argv[1]{}; napi_get_cb_info(env, info, &argc, argv, nullptr, nullptr);
    const bool configured = argc == 1 && amcl::ConfigureUpdateInstallFilesRoot(ReadArgument(env, argv[0]));
    napi_value result; napi_get_boolean(env, configured, &result); return result;
}

}
void registerStorageRootNapi(napi_env env, napi_value exports) {
    const napi_property_descriptor descriptor = {
        "configureStorageRoot", nullptr, ConfigureRoot, nullptr, nullptr, nullptr, napi_default, nullptr
    };
    napi_define_properties(env, exports, 1, &descriptor);
}
}
