version_check <- function(package, version) {
  if (packageVersion(package) < version) {
    stop(sprintf(
      paste("Please upgrade %s to at least %s"),
      package, version))
  }
}


# Save a TIFF at PLOS full-page width (7.5 in, 300 dpi). The plot is laid out
# at width x height and then shrunk to fit, so it looks the same as the PDF.
save_tiff <- function(filename, plot, width, height, target_width = 7.5) {
  s <- target_width / width
  ggsave(filename, plot, device = ragg::agg_tiff,
         width = target_width, height = height * s, dpi = 300,
         scaling = s, compression = "lzw", bg = "white")
}
