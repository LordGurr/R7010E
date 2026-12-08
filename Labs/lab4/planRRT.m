% Path planning
start = [-3.0, 1.0, 0];
goal = [5.5, -4.0, 0];


% Inflate to decrease risk of crash
inflatedMap = copy(occGrid);
inflate(inflatedMap,0.1); 

bounds = double([inflatedMap.XWorldLimits; inflatedMap.YWorldLimits; [-pi pi]]);

ss = stateSpaceDubins(bounds);
ss.MinTurningRadius = 0.05;

stateValidator = validatorOccupancyMap(ss); 
stateValidator.Map = inflatedMap;
stateValidator.ValidationDistance = 0.05;

planner = plannerRRT(ss,stateValidator);
planner.MaxConnectionDistance = 2.5;
planner.MaxIterations = 30000;

function isReached = exampleHelperCheckIfGoal(planner, goalState, newState)
    isReached = false;
    threshold = 0.1;
    if planner.StateSpace.distance(newState, goalState) < threshold
        isReached = true;
    end
end

planner.GoalReachedFcn = @exampleHelperCheckIfGoal;

rng default
[pthObj,solnInfo] = plan(planner,start,goal);

shortenedPath = shortenpath(pthObj,stateValidator);