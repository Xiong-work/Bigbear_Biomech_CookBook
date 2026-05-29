function output = Bertec(input)
%get the calibration matrix for the FP to convert from voltage to Newton.
%input = a vector states the Signal Scaling Factors in the matrix.
%(i.e 500 500 1000 300 200 150)
%output = the matrix that converts the voltage to Newtons;
calibration_factors = input;
%must be numerical;
matrix = zeros(6,6);
%create a 6x6 empty matrix;
matrix(1,1) = calibration_factors(1);
matrix(2,2) = calibration_factors(2);
matrix(3,3) = calibration_factors(3);
matrix(4,4) = calibration_factors(4);
matrix(5,5) = calibration_factors(5);
matrix(6,6) = calibration_factors(6);
output = matrix;
%output will be the matrix you need to convert from voltage to Newtons. 
end