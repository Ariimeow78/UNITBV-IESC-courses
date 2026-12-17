// Types shared by the modules
package fan_pkg;

  typedef enum logic [1:0] {
    OFF      = 2'b00,
    RUN      = 2'b01,
    BOOST    = 2'b10,
    OVERTEMP = 2'b11
  } state_t;

endpackage
