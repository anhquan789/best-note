/// Cử vuốt ngang để chuyển ngày/tuần: +1 (sang sau) khi vuốt sang TRÁI, -1 (về trước) khi vuốt sang PHẢI, 0 nếu không phải cử vuốt hợp lệ.
/// Hợp lệ khi đi đủ xa theo chiều ngang ([minDistance]) và nghiêng ngang rõ rệt so với chiều dọc ([ratio] lần), để không nhầm với cuộn dọc.
int swipeStep(double dx, double dy, {double minDistance = 50, double ratio = 1.5}) {
  if (dx.abs() < minDistance) return 0;
  if (dx.abs() <= ratio * dy.abs()) return 0;
  return dx < 0 ? 1 : -1;
}
