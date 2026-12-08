import random
from statistics import correlation, linear_regression  # Python 3.10+

import matplotlib.pyplot as plt

random.seed(42)  # quita esta línea para datos distintos en cada ejecución

# Datos: y = 3x + 5 + ruido
x = [random.uniform(0, 10) for _ in range(100)]
y = [3 * xi + 5 + random.gauss(0, 2) for xi in x]

m, b = linear_regression(x, y)
r2 = correlation(x, y) ** 2

print(f"y = {m:.3f}x + {b:.3f}")
print(f"R² = {r2:.3f}")
print(f"Predicción para x=12: {m * 12 + b:.3f}")

assert abs(m - 3) < 0.5 and abs(b - 5) < 1.5, "el ajuste se aleja de los valores reales"

plt.scatter(x, y, alpha=0.6, label="datos")
plt.plot([0, 10], [b, m * 10 + b], color="red", label=f"y = {m:.2f}x + {b:.2f}")
plt.xlabel("x")
plt.ylabel("y")
plt.title(f"Regresión lineal (R² = {r2:.3f})")
plt.legend()
plt.savefig("regresion.png", dpi=150)
plt.show()
