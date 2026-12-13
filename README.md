# ABAQUS 2021 – Welding Simulation

A finite element simulation of the welding process developed using **Abaqus 2021**. The model uses user-defined Fortran subroutines to simulate a moving heat source and progressive element activation during welding.

## Model Overview

The simulation consists of a three-dimensional stainless steel plate with appropriate boundary conditions, element sets, and a moving heat source to represent the welding process.

### Model Geometry and Boundary Conditions

A stainless steel plate with dimensions of **100 mm × 50 mm × 6 mm** was considered. Due to geometric symmetry, only half of the plate width was modeled.

Convective coefficient of $25~W/m^2K$ and radiation emissivity of $0.49$ were applied, with an ambient temperature of **25 °C**. The Stefan–Boltzmann constant ($\sigma$) was considered to be $5.67 \times 10^{-8}~W/m^2K^4$.


![Geometry and Boundary Conditions](figures/bcs.png)

### Heat Source Model

A **Goldak double-ellipsoidal heat source** was used to represent the distributed heat input during welding. The heat source consists of two separate ellipsoids, one representing the front portion and the other representing the rear portion of the weld pool.

<img src="figures/goldak.png" alt="Goldak heat source" width="50%">
(Source: Draganov et al., 2024 )

The volumetric heat generation rate is defined separately for the front and rear ellipsoids as:

**Front ellipsoid:**

$$
q_f(x,y,z,t) =
\frac{6\sqrt{3} f_f Q}
{a b c_f \pi \sqrt{\pi}}
\exp\left[
-3\left(
\frac{x^2}{a^2}
+\frac{y^2}{b^2}
+\frac{z^2}{c_f^2}
\right)
\right]
$$

**Rear ellipsoid:**

$$
q_r(x,y,z,t) =
\frac{6\sqrt{3} f_r Q}
{a b c_r \pi \sqrt{\pi}}
\exp\left[
-3\left(
\frac{x^2}{a^2}
+\frac{y^2}{b^2}
+\frac{z^2}{c_r^2}
\right)
\right]
$$

where:

- $Q = \eta V I$ is the net welding power.
- $\eta$ is the welding efficiency.
- $V$ is the welding voltage.
- $I$ is the welding current.
- $a$ and $b$ are the semi-axes defining the heat source width and depth.
- $c_f$ and $c_r$ are the front and rear semi-axes along the welding direction.
- $f_f$ and $f_r$ are the front and rear heat distribution factors, respectively.

The heat distribution factors satisfy:

$$
f_f + f_r = 2
$$

The heat source position is updated with time according to the prescribed welding speed.

The welding parameters and Goldak heat source dimensions used in the simulation are listed below.

| Parameter | Value | Unit |
| :--- | ---: | ---: |
| $V$ | 10 | V |
| $I$ | 70 | A |
| $\eta$ | 0.8 | – |
| $S$ | 2.5 | mm/s |
| $a$ | 2 | mm |
| $b$ | 5 | mm |
| $c_f$ | 3 | mm |
| $c_r$ | 8 | mm |

### Element Sets

An element set was created in the weld region to account for progressive element activation during the welding process.

![Element Sets](figures/elements.png)

### Simulation Results

The resulting temperature distribution from the thermal simulation is shown below.

![Simulation Results](figures/results.png)

## User Subroutines

The simulation uses the following Fortran user subroutines:

- **DFLUX** – Defines the spatially and temporally varying heat flux to simulate the moving welding heat source.
- **UEPACTIVATIONVOL** – Controls progressive element activation to represent the addition of weld material during the welding process.

## Running the Simulation

1. Open the `.cae` file in Abaqus/CAE 2021 to inspect or modify the model.
2. The `.inp` file contains the exported Abaqus model and analysis definitions.
3. Ensure that a compatible Fortran compiler is configured with Abaqus.
4. Submit the analysis using the input file and user subroutines:

```bash
abaqus job=thermal input=thermal.inp user=subroutines.for
```

## Software Requirements

- Abaqus 2021
- Compatible Fortran compiler configured with Abaqus

---

## References

1. Draganov, I., Vitliemov, V., Angelov, Y., Mileva, S., Ferdinandov, N., Gospodinov, D., & Radev, R. (2024). Multi-Criteria Calibration of a Thermo-Mechanical Model of Steel Plate Welding in Vacuum. Journal of Manufacturing and Materials Processing, 8(5), 225.
