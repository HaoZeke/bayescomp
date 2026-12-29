# bayescomp color palettes

Named color palettes for benchmark comparison plots. The `bayescomp`
palette is designed for colorblind accessibility.

## Usage

``` r
bc_colors

bc_colors_discrete
```

## Format

Two named character vectors, each with eight hexadecimal RGB values.

An object of class `character` of length 8.

An object of class `character` of length 8.

## Value

`bc_colors` gives a colour by name. `bc_colors_discrete` holds the same
colours in plotting order, starting with coral and sky.

## See also

[`bc_plot_conditional()`](https://haozeke.github.io/bayescomp/reference/bc_plot_conditional.md)

## Examples

``` r
bc_colors_discrete[1:2]
#>     coral       sky 
#> "#FF655D" "#1E88E5" 
# Use method names to keep the legend consistent when the order changes.
method_colors <- stats::setNames(unname(bc_colors[c("coral", "sky")]),
                                  c("CINEB", "MMF"))
method_colors[c("MMF", "CINEB")]
#>       MMF     CINEB 
#> "#1E88E5" "#FF655D" 
```
