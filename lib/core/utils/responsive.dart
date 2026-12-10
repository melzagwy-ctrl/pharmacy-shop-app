int productColumnsForWidth(double width) {
  if (width >= 1100) {
    return 4;
  }
  if (width >= 760) {
    return 3;
  }
  return 2;
}

int columnsForWidth(double width) {
  if (width >= 900) {
    return 3;
  }
  if (width >= 600) {
    return 2;
  }
  return 1;
}
