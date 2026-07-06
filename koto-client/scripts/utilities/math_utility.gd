# 数学工具
# 提供角度、扇形检测、网格坐标转换等通用方法
class_name MathUtility extends AbstractUtility

const NAME: String = "MathUtility"

func get_utility_name() -> String:
    return NAME

func init() -> void:
    pass

# 将角度规范化到 [-180, 180] 范围
func normalize_angle_deg(angle_deg: float) -> float:
    while angle_deg > 180.0:
        angle_deg -= 360.0
    while angle_deg < -180.0:
        angle_deg += 360.0
    return angle_deg

# 计算从 from_pos 到 to_pos 的角度（度）
func angle_to_deg(from_pos: Vector2, to_pos: Vector2) -> float:
    return rad_to_deg((to_pos - from_pos).angle())

# 判断目标方向是否在以 forward_dir 为前方、half_angle_deg 为半角的扇形内
func is_in_sector(forward_dir: Vector2, to_target_dir: Vector2, half_angle_deg: float) -> bool:
    if half_angle_deg >= 180.0:
        return true
    var angle: float = rad_to_deg(acos(clamp(forward_dir.dot(to_target_dir.normalized()), -1.0, 1.0)))
    return angle <= half_angle_deg

# 在屏幕外圆周上随机生成一个点（以中心为 origin，半径 radius）
func random_point_on_circle(origin: Vector2, radius: float) -> Vector2:
    var angle: float = randf() * TAU
    return origin + Vector2(cos(angle), sin(angle)) * radius

# 线性插值平滑角度（度）
func lerp_angle_deg(from_deg: float, to_deg: float, weight: float) -> float:
    return rad_to_deg(lerp_angle(deg_to_rad(from_deg), deg_to_rad(to_deg), weight))
