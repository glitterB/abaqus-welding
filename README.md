# ABAQUS 2021 – Welding Simulation

A finite element simulation of the welding process developed using **Abaqus 2021**. The model uses user-defined Fortran subroutines to simulate a moving heat source and progressive element activation during welding.

## Model Overview

The simulation consists of a three-dimensional stainless steel plate with appropriate boundary conditions, element sets, and a moving heat source to represent the welding process.

### Model Geometry and Boundary Conditions

A stainless steel plate with dimensions of **100 mm × 50 mm × 6 mm** was considered. Due to geometric symmetry, only half of the plate width was modeled.

Convection and radiation boundary conditions were applied, with an ambient temperature of **25 °C**.

![Geometry and Boundary Conditions](figures/bcs.png)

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