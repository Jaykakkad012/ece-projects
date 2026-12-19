# BER of LDPC codes over an AWGN channel

Monte Carlo simulation of rate-1/2 LDPC-coded BPSK with sum-product decoding, in toolbox-free MATLAB-compatible code.

![BER against Eb/N0](images/ber.png)

## Method

- **Codes:** (1008, 504) and (504, 252) regular codes with column weight 3 and no 4-cycles, following MacKay's Construction 1A.
- **Channel:** BPSK over AWGN, with noise variance set from Eb/N0 and the code rate.
- **Decoder:** LLR-domain sum-product with a flooding schedule. It stops when the syndrome is zero or after 500 iterations.
- **Stopping rule:** each point runs until 60 frame errors or 30,000 frames.
- **Uncertainty:** 95% Poisson intervals. Points with no errors are shown as upper bounds, not as zero.

## Results

| Result | Value |
|---|---|
| Eb/N0 for BER 1e-4, N = 1008 | about 2.25 dB |
| Eb/N0 for BER 1e-4, N = 504 | about 2.66 dB |
| Eb/N0 for BER 1e-4, uncoded BPSK (theory) | 8.40 dB |
| Coding gain at BER 1e-4, N = 1008 | about 6 dB |
| BER at 2.0 dB with 5 and 20 iterations, N = 1008 | 2.3e-2 and 2.2e-3 |

## Limitations

- This is an independent implementation, not a reproduction of the published curves. The original matrices and plotted data were not available.
- Results were produced in GNU Octave 8.4. The code has not been run in MATLAB.

## Reference

D. J. C. MacKay, "Good error-correcting codes based on very sparse matrices," IEEE Transactions on Information Theory, vol. 45, no. 2, pp. 399-431, 1999.
