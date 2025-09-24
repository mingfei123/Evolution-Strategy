classdef ES < ALGORITHM
% <single> <real> <large/none>
% (μ, λ) Evolution Strategy
% mu    ---  10 --- Number of parents
% lambda---  40 --- Number of offspring
% sigma --- 0.2 --- Initial mutation step size
% tau   --- 0.1 --- Learning rate for step size adaptation

    methods
        function main(Algorithm,Problem)
            %% Parameter setting
            [mu,lambda,sigma,tau] = Algorithm.ParameterSet(10,40,0.2,0.1);

            %% Generate random parent population
            %   Pop:   parent solutions
            %   Step:  individual step sizes (one per decision variable)
            Pop  = Problem.Initialization(mu);
            Step = sigma*ones(mu,Problem.D);

            %% Optimization
            while Algorithm.NotTerminated(Pop)
                % -------- 1. Offspring generation --------
                OffDec = zeros(lambda,Problem.D);
                OffStep = zeros(lambda,Problem.D);
                for i = 1:lambda
                    % Randomly select a parent
                    p = randi(mu);
                    % Adaptive mutation step size
                    step_i = Step(p,:).*exp(tau*randn(1,Problem.D));
                    % Gaussian mutation
                    OffDec(i,:) = Pop(p).dec + step_i.*randn(1,Problem.D);
                    OffStep(i,:) = step_i;
                end
                Offspring = Problem.Evaluation(OffDec);

                % -------- 2. Selection --------
                % Select the best mu individuals from offspring
                [~,rank] = sortrows(Offspring.objs);
                Pop  = Offspring(rank(1:mu));
                Step = OffStep(rank(1:mu),:);
            end
        end
    end
end
