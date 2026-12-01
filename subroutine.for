C========== MODULE ==========      
	  MODULE global_data
		  IMPLICIT NONE
		  REAL*8 :: ff, fr
		  REAL*8 :: V_torch = 2.5D0 !mm/ sec
		  REAL*8 :: PI = 3.1415926535898D0
		  REAL*8 :: a = 2.0D0 !mm
		  REAL*8 :: b = 5.0D0 !mm
		  REAL*8 :: cf = 3.0D0 !mm
		  REAL*8 :: cr = 8.0D0 !mm
	  END MODULE global_data
	  
C========== DFLUX ==========
	  SUBROUTINE DFLUX(FLUX,SOL,KSTEP,KINC,TIME,NOEL,NPT,COORDS,
     1                 JLTYP,TEMP,PRESS,SNAME)
	  USE global_data
	  INCLUDE 'ABA_param.inc'
	  
      DIMENSION FLUX(2), TIME(2), COORDS(3)
      CHARACTER*80 SNAME

C----- Variable declarations
      REAL*8 X, Y, Z, XC, YC, ZC
      REAL*8 eta, V, I, Q
      REAL*8 Q_peak, ARG, c_val

C----- Coordinates from Abaqus
      X = COORDS(1) ! Length
      Y = COORDS(2) ! Height
      Z = COORDS(3) ! Width

C----- Moving heat source center
      XC = 0.0D0 + V_torch * TIME(2)
      YC = 0.0D0
      ZC = 0.0D0
      
C----- Heat Input
      eta = 0.8D0
      V   = 10.0D0
      I   = 70.0D0
      Q   = eta * V * I * 1000 !N-mm/sec

C----- Initialize flux
      FLUX(1) = 0.0D0
      FLUX(2) = 0.0D0

C----- Fractions to ensure Peak Continuity
      ff = (2*cf)/(cf+cr)
      fr = (2*cr)/(cf+cr)

C----- GOLDAK CALCULATION

      Q_base = (6.0D0 * SQRT(3.0D0) * Q) / (a * b * PI * SQRT(PI))

      IF (X .GE. XC) THEN
          c_val  = cf
          Q_peak = Q_base * (ff / cf)
      ELSE
          c_val  = cr
          Q_peak = Q_base * (fr / cr)
      ENDIF
      ARG = -3.0D0 * ( ((X-XC)**2)/(a**2) + 
     &                 ((Y-YC)**2)/(b**2)     + 
     &                 ((Z-ZC)**2)/(c_val**2))

C----- Set Heat Flux
      FLUX(1) = Q_peak * EXP(ARG)
      RETURN
      END

C========== UEPACTIVATIONVOL ==========
       SUBROUTINE UEPACTIVATIONVOL(
     * LFLAGS, EPANAME, NOEL, NELEMNODES, IELEMNODES, MCRD, 
     * COORDNODES, UNODES, KSTEP, KINC, TIME, DTIME, TEMP, 
     * NPREDEF, PREDEF, NSVARS, SVARS, SOL, SOLINC, VOLFRACT, 
     * NVOLUMEADDEVENTS, VOLFRACTADDED, CSIADDED)
	 
	  USE global_data
	  INCLUDE 'aba_param.inc'

      dimension lFlags(*), iElemNodes(nElemNodes),
     * coordNodes(mcrd,nElemNodes), uNodes(mcrd,nElemNodes),
     * time(2), temp(2,nElemNodes), predef(2,npredef,nElemNodes),
     * svars(2,nsvars), sol(nElemNodes), solinc(nElemNodes),
     * volFract(*), volFractAdded(*), csiAdded(3,*)

	  integer k
      real*8 x_min, x_t
      real*8 lead_x
      
      x_t = V_torch * TIME(2)

C----- ELEMENT NODAL MINIMUM X POSITION
      x_min = coordNodes(1,1)
      do k = 2, nElemNodes
          x_min = min(x_min, coordNodes(1,k))
      end do

C----- ACTIVATION CRITERION
	  volFractAdded(1) = 0.0D0
      if (volFract(1) .lt. 1.0D0) then
          lead_x = cf
          if (x_t .ge. x_min - lead_x) then
              volFractAdded(1) = 1.0D0
          endif
      endif
      return
      end