
function state = fluidProperties(fluid, mode, P, value)
% FLUIDPROPERTIES Thermodynamic state calculator.
%
% fluid: 'Water/Steam', 'Air (ideal)', 'Nitrogen',
%        'R134a', or 'R245fa'
% mode:  'PT', 'PS', or 'PH'
% P:     MPa
%
% PT: value = temperature (C)
% PS: value = entropy (kJ/kg/K)
% PH: value = enthalpy (kJ/kg)
%
% Returns P, T, h, s, x, phase, fluid.

    if ~isscalar(P) || ~isfinite(P) || P <= 0
        error('Pressure must be positive and finite.');
    end

    if ~isscalar(value) || ~isfinite(value)
        error('Property input must be finite.');
    end

    fluid = char(fluid);
    mode = upper(char(mode));

    if ~ismember(mode, {'PT','PS','PH'})
        error('Property mode must be PT, PS, or PH.');
    end

    state.P = P;
    state.T = NaN;
    state.h = NaN;
    state.s = NaN;
    state.x = NaN;
    state.phase = 'Unknown';
    state.fluid = fluid;

    switch fluid

        case {'Water/Steam','Liquid Water'}
            % XSteam uses pressure in bar.
            if P < 0.000611 || P > 100
                error('Water pressure is outside XSteam limits.');
            end

            Pb = P * 10;

            switch mode
                case 'PT'
                    state.T = value;
                    state.h = XSteam('h_pT', Pb, value);
                    state.s = XSteam('s_pT', Pb, value);

                case 'PS'
                    state.s = value;
                    state.h = XSteam('h_ps', Pb, value);
                    state.T = XSteam('T_ph', Pb, state.h);

                case 'PH'
                    state.h = value;
                    state.T = XSteam('T_ph', Pb, value);
                    state.s = XSteam('s_ph', Pb, value);
            end

            % Determine water phase from saturation enthalpies.
            if P < 22.064
                hf = XSteam('hL_p', Pb);
                hg = XSteam('hV_p', Pb);

                if all(isfinite([hf,hg])) && hg > hf
                    tol = 1e-5 * (hg - hf);

                    if state.h < hf - tol
                        state.phase = 'Compressed liquid';

                    elseif state.h > hg + tol
                        state.phase = 'Superheated vapor';

                    else
                        state.x = min(1,max(0, ...
                            (state.h-hf)/(hg-hf)));

                        if state.x <= 1e-6
                            state.phase = 'Saturated liquid';
                        elseif state.x >= 1-1e-6
                            state.phase = 'Saturated vapor';
                        else
                            state.phase = 'Saturated mixture';
                        end
                    end
                end
            else
                state.phase = 'Supercritical region';
            end

        case 'Air (ideal)'
            % Constant-specific-heat ideal-gas approximation.
            % Reference: P0 = 0.1 MPa, T0 = 300 K.
            cp = 1.005;       % kJ/(kg K)
            R = 0.287;        % kJ/(kg K)
            P0 = 0.1;         % MPa
            T0 = 300;         % K

            switch mode
                case 'PT'
                    TK = value + 273.15;

                case 'PS'
                    TK = T0 * exp( ...
                        (value + R*log(P/P0))/cp);

                case 'PH'
                    TK = value/cp + 273.15;
            end

            if TK <= 0 || ~isfinite(TK)
                error('Invalid ideal-gas temperature.');
            end

            state.T = TK - 273.15;
            state.h = cp * state.T;
            state.s = cp*log(TK/T0) - R*log(P/P0);
            state.phase = 'Gas';


        case {'Nitrogen','R134a','R245fa'}

            % Convert MPa to Pa for CoolProp
            Pa = P * 1e6;

            try
                switch mode

                    case 'PT'
                        % Known: pressure and temperature
                        TK = value + 273.15;

                        hSI = coolPropValue( ...
                            'H','P',Pa,'T',TK,fluid);

                        sSI = coolPropValue( ...
                            'S','P',Pa,'T',TK,fluid);

                    case 'PS'
                        % Known: pressure and entropy
                        sSI = value * 1000;

                        % Calculate enthalpy FIRST
                        hSI = coolPropValue( ...
                            'H','P',Pa,'S',sSI,fluid);

                        % Then calculate temperature
                        TK = coolPropValue( ...
                            'T','P',Pa,'H',hSI,fluid);

                    case 'PH'
                        % Known: pressure and enthalpy
                        hSI = value * 1000;

                        % Calculate temperature
                        TK = coolPropValue( ...
                            'T','P',Pa,'H',hSI,fluid);

                        % Calculate entropy
                        sSI = coolPropValue( ...
                            'S','P',Pa,'H',hSI,fluid);

                end

                % Convert SI units to project units
                state.T = TK - 273.15;
                state.h = hSI / 1000;
                state.s = sSI / 1000;

                % Determine vapor quality
                q = coolPropValue( ...
                    'Q','P',Pa,'H',hSI,fluid);

                if isfinite(q) && q >= 0 && q <= 1
                    state.x = q;

                    if q <= 1e-6
                        state.phase = 'Saturated liquid';

                    elseif q >= 1-1e-6
                        state.phase = 'Saturated vapor';

                    else
                        state.phase = 'Saturated mixture';
                    end


                else
                    % Vapor quality is undefined outside
                    % the saturated two-phase region.
                    state.x = NaN;

                    % Determine the actual single-phase region.
                    phaseName = coolPropPhase(Pa,hSI,fluid);

                    switch lower(phaseName)

                        case 'gas'
                            state.phase = 'Gas';

                        case 'liquid'
                            state.phase = 'Compressed liquid';

                        case 'supercritical_gas'
                            state.phase = 'Supercritical gas';

                        case 'supercritical_liquid'
                            state.phase = 'Supercritical liquid';

                        case 'supercritical'
                            state.phase = 'Supercritical';

                        case 'critical_point'
                            state.phase = 'Critical point';

                        otherwise
                            error('Unrecognized CoolProp phase: %s', ...
                                phaseName);
                    end
                end


            catch ME
                error('FluidProperties:CoolProp', ...
                    ['CoolProp could not calculate this state. ' ...
                    'Details: %s'], ME.message);
            end


        otherwise
            error('Unsupported working fluid: %s', fluid);
    end

    % Reject invalid lookup results.
    vals = [state.T,state.h,state.s];

    if any(~isfinite(vals)) || ~isreal(vals)
        error('Invalid thermodynamic state or lookup failed.');
    end

end
