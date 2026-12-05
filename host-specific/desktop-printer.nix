{ pkgs, ... }:
{
  services.printing.drivers = [ pkgs.brlaser ];

  hardware.printers = {
    ensureDefaultPrinter = "Brother_HL-L2300D_series";
    ensurePrinters = [
      {
        name = "Brother_HL-L2300D_series";
        description = "Brother HL-L2300D series";
        deviceUri = "usb://Brother/HL-L2300D%20series?serial=U63878H0N343614";
        model = "drv:///brlaser.drv/brl2300d.ppd";
      }
    ];
  };
}
