{
  programs.firefox = {
    enable = true;

    profiles.default = {
      id = 0;
      isDefault = true;
      settings = {
        # Enable experimental PWA-style taskbar tabs.
        "browser.taskbarTabs.enabled" = true;
      };
    };
  };
}
