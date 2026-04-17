function PlayMovie(data,solution,varargin)

% PlayMovie(data,solution)
% Play a movie with the animation of the motion for the simulation

% PlayMovie(data,solution,frames2show)
% Play a movie with the animation of the motion only for frames indicated in vector frames2show
% Example: PlayMovie(data,solution,[1:10])

figure
if nargin>2
    frames2show=varargin{1};
else
    frames2show=[1:data.nPoints-1];
end

for i=1:size(solution.x,1)
   R12(i,:)=solution.ringPosition(1,:,i);
   R34(i,:)=solution.ringPosition(2,:,i);
end

for i=frames2show
    PlotResult(data,solution,i)
    plot(R12(1:i,1),R12(1:i,2),'b');
    plot(R34(1:i,1),R34(1:i,2),'b');
    pause(0.1);   
end
