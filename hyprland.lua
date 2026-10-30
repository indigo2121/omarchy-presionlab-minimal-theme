-- PRESIONLAB Minimal: borde de 1px. La ventana activa (la que sigue al mouse)
-- se resalta con una línea roja arriba que se desvanece en gris por los lados.
local active_border_color = {
  colors = {
    "rgb(ee0000)", "rgb(292929)", "rgb(292929)", "rgb(292929)", "rgb(292929)",
    "rgb(292929)", "rgb(292929)", "rgb(292929)", "rgb(292929)", "rgb(292929)",
  },
  angle = 90,
}
local inactive_border_color = "rgb(292929)"

hl.config({
  general = {
    border_size = 1,
    col = {
      active_border = active_border_color,
      inactive_border = inactive_border_color,
    },
  },

  group = {
    col = {
      border_active = active_border_color,
      border_inactive = inactive_border_color,
    },
  },

  decoration = {
    rounding = 0,
    shadow = {
      enabled = false,
    },
  },
})
