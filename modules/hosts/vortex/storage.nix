{
  hosts.vortex.module = {
    disko.devices = {
      disk.main.content.partitions = {
        ESP = {
          start = "1M";
          end = "500M";
        };
        # Large builds and test sandboxes would fill the RAM-backed root;
        # keep /tmp on disk and empty it at boot instead.
        root.content.subvolumes.tmp = {
          mountpoint = "/tmp";
          mountOptions = [ "noatime" ];
        };
      };
      nodev."/" = {
        fsType = "tmpfs";
        mountOptions = [
          "mode=755"
          "size=8G"
          "noatime"
        ];
      };
    };

    boot.tmp.cleanOnBoot = true;
  };
}
