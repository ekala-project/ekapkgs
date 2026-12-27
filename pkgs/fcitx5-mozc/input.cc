#include <fcitx/instance.h>
#include <fcitx/addonmanager.h>
#include <fcitx/inputcontextmanager.h>
#include <fcitx/inputmethodmanager.h>
#include <fcitx/inputmethodgroup.h>
#include <fcitx-utils/eventdispatcher.h>
#include <fcitx-utils/key.h>
#include <fcitx-utils/log.h>
#include <fcitx-module/testfrontend/testfrontend_public.h>
#include <utility>

int main(int argc, char **argv) {
  using namespace fcitx;
  Instance instance(argc, argv);
  instance.addonManager().registerDefaultLoader(nullptr);
  instance.eventDispatcher().schedule([&] {
    auto *frontend = instance.addonManager().addon("testfrontend");
    FCITX_ASSERT(frontend);
    FCITX_ASSERT(instance.addonManager().addon("mozc", true));
    auto &manager = instance.inputMethodManager();
    auto group = manager.currentGroup();
    group.inputMethodList().clear();
    group.inputMethodList().emplace_back("mozc");
    manager.setGroup(std::move(group));
    auto id = frontend->call<ITestFrontend::createInputContext>("mozc-test");
    auto *context = instance.inputContextManager().findByUUID(id);
    FCITX_ASSERT(context && instance.inputMethod(context) == "mozc");
    frontend->call<ITestFrontend::pushCommitExpectation>("あ");
    for (auto key : {"a", "Return"}) {
      frontend->call<ITestFrontend::keyEvent>(id, Key(key), false);
      frontend->call<ITestFrontend::keyEvent>(id, Key(key), true);
    }
    frontend->call<ITestFrontend::destroyInputContext>(id);
    instance.exit();
  });
  return instance.exec();
}
