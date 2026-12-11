filename = 'uneven_wall_follow.gif';
save_gif=false;

%for T= 1:1:100
<<<<<<< HEAD
<<<<<<< HEAD
for T= 1:3:length(theta.Time)
=======
for T= 1:10:length(theta.Time)
>>>>>>> 0fae3d5b37dd33b6ebedfcaeeaeec69db55e39af
=======
for T= 1:10:length(theta.Time)
>>>>>>> 0fae3d5b37dd33b6ebedfcaeeaeec69db55e39af

    t = theta.Time(T);

    k = find(points.Time==t);
<<<<<<< HEAD
<<<<<<< HEAD
    try
        %plot(points.Data(:,1,k),points.Data(:,2,k),'o')

        map = occupancyMap(occGridGen.Data(:,:,T),20q);

        width  = diff(map.XWorldLimits);
        height = diff(map.YWorldLimits);
        map.GridLocationInWorld = [-width/2, -height/2];
        show(map)
    catch ME
        warning('Error %s %s', ME.message)
    end
    hold on
    %plotPosHead(x,y,theta)
    plot(x.Data, y.Data, 'b-', 'LineWidth', 1.5); 

=======
=======
>>>>>>> 0fae3d5b37dd33b6ebedfcaeeaeec69db55e39af
    plot(points.Data(:,1,k),points.Data(:,2,k),'o')
    hold on
    %plotPosHead(x,y,theta)
    plot(x.Data, y.Data, 'b-', 'LineWidth', 1.5); 
<<<<<<< HEAD
>>>>>>> 0fae3d5b37dd33b6ebedfcaeeaeec69db55e39af
=======
>>>>>>> 0fae3d5b37dd33b6ebedfcaeeaeec69db55e39af
    hold on
    %k = find(theta.Time==t)
    psi_arrow = theta.Data(T);
    u = cos(psi_arrow);
    v = sin(psi_arrow);
    x_arrow = x.Data(T);
    y_arrow = y.Data(T);

    quiver(x_arrow, y_arrow, u, v, 0.5, 'r', 'LineWidth', 1.5, 'MaxHeadSize', 0.5);
    hold on
    if exist('line', 'var') == 1
        a = line.Data(1,:,T);
        b = line.Data(2,:,T);
        c = line.Data(3,:,T);
    
        x_line = linspace(x_arrow-5, x_arrow+5, 100);
        y_line = -(a * x_line + c) / b;
    
        plot(x_line, y_line, 'LineWidth', 2)
    end
<<<<<<< HEAD
<<<<<<< HEAD
    %xlim([x_arrow-4 x_arrow+4])
    %ylim([y_arrow-4 y_arrow+4])

=======
    xlim([x_arrow-10 x_arrow+10])
>>>>>>> 0fae3d5b37dd33b6ebedfcaeeaeec69db55e39af
=======
    xlim([x_arrow-10 x_arrow+10])
>>>>>>> 0fae3d5b37dd33b6ebedfcaeeaeec69db55e39af
    axis equal
    %ylim([-10 -6])
    hold off
    pause(0.01);

    % Capture current figure
    
    if(save_gif)
        % Write to GIF
        frame = getframe(gcf);
        im = frame2im(frame);
        [imind, cm] = rgb2ind(im, 256);
        if T == 1
            imwrite(imind, cm, filename, 'gif', ...
                'LoopCount', inf, 'DelayTime', 0.01);
        else
            imwrite(imind, cm, filename, 'gif', ...
                'WriteMode', 'append', 'DelayTime', 0.01);
        end
    end
end




%total_points = reshape(permute(points.Data, [1, 3, 2]), [], size(points.Data, 2));
%plot(total_points(:,1),total_points(:,2),'o')
