# Disk layout, applied by nixos-anywhere (this wipes the disk!) and used for
# the disk image.
# The disk has both a BIOS boot partition and an ESP, because Hetzner Cloud
# servers boot with either legacy BIOS or UEFI, depending on the server type.
{
  disko.devices.disk.main = {
    type = "disk";
    device = "/dev/sda";
    # only for the disk image; has to fit on the smallest server (40 GB)
    imageName = "coding-server";
    imageSize = "36G";
    content = {
      type = "gpt";
      partitions = {
        bios = {
          size = "1M";
          type = "EF02";
        };
        esp = {
          size = "512M";
          type = "EF00";
          content = {
            type = "filesystem";
            format = "vfat";
            mountpoint = "/boot";
            mountOptions = [ "umask=0077" ];
          };
        };
        root = {
          size = "100%";
          content = {
            type = "filesystem";
            format = "ext4";
            mountpoint = "/";
          };
        };
      };
    };
  };
}
