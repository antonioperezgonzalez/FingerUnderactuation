function [residual,F,R,forcesRing]=FunError(x,data,F5)

% [residual,F,R,forcesRing]=FunError(x,data,F5) computes the residual, R,
% and forcesRing for input x(vector of unknowns), data and F5 value

% force in each finger
F=ForceFinger(x(1:3),data.Fy);
% position of the sliding rings
[R]=RingPosition(x,data);
% error in force equilibrium for the rings
forcesRing12=RingForce(R(1,:),data.O(1,:),data.O(2,:),R(2,:),F(1), F(2), F(3));
forcesRing34=RingForce(R(2,:),R(1,:),data.O(3,:),data.P,F(3), F(3), F5); % F4 is considered equal to F3
forcesRing=[forcesRing12;forcesRing34];
residual=abs(F(1)-F(2))+sum(abs(forcesRing12))+sum(abs(forcesRing34));
% disp(table(residual,x,F5))
%PlotResult(data,R,forcesRing);
%pause(0.5)
%clf



function F=ForceFinger(x,forceParameters)

% force in fingers for excursion x given the parameters k for the 2º order equation: F=k(1)+k(2)*x+k(3)*x^2

for i=1:numel(x)
k=forceParameters(i,:); % parameters in Force-excursion equation for finger i
F(i)=k(1)+k(2)*x(i)+k(3)*x(i)^2; % force F(i) in the finger i for excursion x(i)
end


function NetForce=RingForce(RingPosition,DistalPoint1,DistalPoint2,ProximalPoint,Fdist1,Fdist2,Fprox)

% Net force in the ring with 3 cables given the positions (distal points and proximal point),
% the RingPosition and the forces: Proximal force (Fprox) and Distal forces (Fdist1,Fdist2)

R=RingPosition;
D1=DistalPoint1;
D2=DistalPoint2;
P=ProximalPoint;
F1=(D1-R)/norm(D1-R)*Fdist1;
F2=(D2-R)/norm(D2-R)*Fdist2;
F3=(P-R)/norm(P-R)*Fprox;
NetForce=F1+F2+F3; %net force in the ring (x,y)








