function [R]=RingPosition(x,data)

% [R]=RingPosition(x,data)
% Calculates the position of the sliding rings R
% from x(excrusion in cables and c12,c34), initial L12,L34 and the position of P, O1,O2,O3
% x(1) is the excursion in finger 1
% x(2) is the excursion in finger 2
% x(3) is the excursion in finger 3
% x(4) is the fraction of tendon between O1 and R12:(c12=L1/(L1+L2))
% x(5) is the fraction of tendon between O3 and R34 (c34=L3/(L3+L4))
%
% !! (Only valid for configuration with two rings
% R12 between 1 and 2 fingers and R34 between R12 and finger 3)

c=x(4:5); %fraction for position of sliding ring

% L=data.L12+x(1)+x(2);
% b=FunDistanceBetweenPoints(data.O(1,:),data.O(2,:));
% clim1=(L^2-b^2)/2/L^2
% if c(1)>clim1
%     c(1)=clim1*0.9;
% end
L1=c(1)*(data.L12+x(1)+x(2));
L2=(1-c(1))*(data.L12+x(1)+x(2));
R12=Triangle(data.O(1,:),data.O(2,:),L1,L2,+1);

L3=c(2)*(data.L34+x(3));
L4=(1-c(2))*(data.L34+x(3));

R34=Triangle(R12,data.O(3,:),L4,L3,+1);
R=[R12;R34];


function P3=Triangle(P1,P2,L1,L2,vertexSide)
% solves the position of the vertex (P3) of a triangle given the base (P1,P2) 
% and the length of the other sides (L1,L2)
% vertexSide is +1 for vertex to the right from 1 to 2 or -1 for vertex to
% the left

Lbase=FunDistanceBetweenPoints(P1,P2); %base length
coseno=(Lbase^2+L1^2-L2^2)/2/Lbase/L1;
alfa=acos(coseno); %angle between base and L1 (cosine theorem)
u=(P2-P1)/norm(P2-P1); %unit vector in the base
v=vertexSide*[u(2),-u(1)]; %unit vector perpendicular to base and pointing to vertexSide
P3=P1+u*L1*cos(alfa)+v*L1*sin(alfa); %position of vertex P3


