# SSSF Turbine Engineering Laboratory (AME 310)

This is the MATLAB App Designer project authored by Oscar Olivas.

## Run
1. Open `SteamTurbineApp.mlapp` in MATLAB App Designer (MATLAB Online recommended).
2. Keep the `.mlapp` and all MATLAB `.m` files together in this directory.
3. The app initializes `CoolProp` from the nearby `python_packages/` folder at startup.
4. Use `Run Simulation` to evaluate the current operating state. Open `Laboratory Mode` for parameter investigations, missions, and comparisons.

## Dependencies
- MATLAB with App Designer / UI Figure support.
- `XSteam.m`, included as a third-party water/steam property library. See `THIRD_PARTY_NOTICES.md`.
- A compatible Python interpreter for the platform, plus CoolProp 8.1.0 and NumPy 2.5.5, provided as the saved `python_packages/` installation.
- If the saved binary packages do not match your interpreter or system, install compatible packages and adjust initialization accordingly. `setupCoolProp.m` provides an alternative user-package installation path.

## Source PDF
`AME310_OscarOlivas_Complete_Source_Code.pdf` lists the App Designer MATLAB class and all 14 supporting author/project MATLAB functions. Third-party library internals are not duplicated in the code PDF.

## Note
The bundled program files have not been refactored or retested in MATLAB. Only non-functional File Exchange export markers at the end of helper files have been removed.
