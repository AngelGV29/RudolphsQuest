/// @description Muestra una bandera provisional de meta
var PreviousColor = draw_get_color();
draw_set_color(#f6ce75);
draw_rectangle(x - 1, y - 38, x + 1, y, false);
draw_set_color(#53e69e);
draw_triangle(x + 1, y - 38, x + 17, y - 32, x + 1, y - 25, false);
draw_set_color(PreviousColor);
