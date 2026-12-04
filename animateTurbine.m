function animateTurbine(ax)
% ANIMATETURBINE 
% Animate a symbolic turbine rotor.

% Remove any previous rotor.
delete(findobj(ax,'Tag','AnimatedRotor'));

cx = 5.5;
cy = 3.5;
radius = 1.2;
blades = 6;

hold(ax,'on');

rotor = gobjects(blades,1);

for k = 1:blades
    rotor(k) = plot(ax,[cx cx],[cy cy], ...
        'Color',[0.2 0.35 0.55], ...
        'LineWidth',5, ...
        'Tag','AnimatedRotor');
end

% Rotor animation
for frame = 1:18

    angle0 = frame*pi/9;

    for k = 1:blades
        theta = angle0 + ...
            2*pi*(k-1)/blades;

        rotor(k).XData = ...
            [cx cx+radius*cos(theta)];

        rotor(k).YData = ...
            [cy cy+radius*sin(theta)];
    end

    drawnow limitrate;
    pause(0.03);
end

hold(ax,'off');
end
