function state = steamProperties(mode, P, value)
% Convert MPa to bar for XSteam
Pbar = P * 10;

% Basic input validation
if ~isscalar(P) || ~isfinite(P) || P <= 0
    error('Pressure must be a positive finite scalar.');
end

if ~isscalar(value) || ~isfinite(value)
    error('The second property must be a finite scalar.');
end

% Select property pair
switch upper(char(mode))

    case 'PT'
        T = value;
        h = XSteam('h_pT', Pbar, T);
        s = XSteam('s_pT', Pbar, T);

    case 'PS'
        s = value;
        h = XSteam('h_ps', Pbar, s);
        T = XSteam('T_ph', Pbar, h);

    case 'PH'
        h = value;
        T = XSteam('T_ph', Pbar, h);
        s = XSteam('s_ph', Pbar, h);

    otherwise
        error('Mode must be PT, PS, or PH.');
end

% Verify lookup results
if any(~isfinite([h, s, T]))
    error('Invalid steam state or XSteam lookup failed.');
end

% Identify phase using saturation enthalpies
% XSteam uses approximately 0.000611 to 22.064 MPa
% as the water saturation-pressure range.
x = NaN;
phase = 'Unknown';

if P >= 0.000611 && P < 22.064
    hf = XSteam('hL_p', Pbar);
    hg = XSteam('hV_p', Pbar);

    tolerance = 1e-5 * max(1, hg - hf);

    if h < hf - tolerance
        phase = 'Compressed liquid';

    elseif h > hg + tolerance
        phase = 'Superheated vapor';

    elseif h >= hf && h <= hg
        x = (h - hf) / (hg - hf);

        if x <= 1e-6
            phase = 'Saturated liquid';
        elseif x >= 1 - 1e-6
            phase = 'Saturated vapor';
        else
            phase = 'Saturated mixture';
        end

    else
        phase = 'Near saturation boundary';
    end

else
    phase = 'Outside saturation region';
end

% Package results into a structure
state.P = P;        % MPa
state.T = T;        % Celsius
state.h = h;        % kJ/kg
state.s = s;        % kJ/(kg K)
state.x = x;        % Vapor quality
state.phase = phase;

end
