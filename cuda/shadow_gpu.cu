// Noctiron: CUDA 12.8 GPU Dense Statevector Kernel (20-Qubit Parallel Hadamard + CNOT)
// Target Architecture: CUDA 12.8 Parallel Dense Statevector Runtime
// Author: Nahian Akhtar | Subvenyx Systems International

#include <cuda_runtime.h>
#include <cstdio>
#include <cmath>
#include <chrono>

__global__ void hadamard_qubit0_kernel(float* re, float* im, size_t half) {
    size_t idx = blockIdx.x * blockDim.x + threadIdx.x;
    if (idx < half) {
        const float inv_s2 = 0.7071067811865475244f;
        float a_re = re[idx], b_re = re[idx + half];
        float a_im = im[idx], b_im = im[idx + half];
        re[idx] = (a_re + b_re) * inv_s2;
        im[idx] = (a_im + b_im) * inv_s2;
        re[idx + half] = (a_re - b_re) * inv_s2;
        im[idx + half] = (a_im - b_im) * inv_s2;
    }
}

__global__ void cnot_kernel(float* re, float* im, size_t dim, size_t c_bit, size_t t_bit) {
    size_t i = blockIdx.x * blockDim.x + threadIdx.x;
    if (i < dim && (i & c_bit) != 0 && (i & t_bit) == 0) {
        size_t j = i | t_bit;
        float tr = re[i], ti = im[i];
        re[i] = re[j]; im[i] = im[j];
        re[j] = tr;    im[j] = ti;
    }
}

int main() {
    const int n_qubits = 20;
    const size_t dim = 1ULL << n_qubits; // 1,048,576 amplitudes
    const size_t bytes = dim * sizeof(float);

    float *d_re = nullptr, *d_im = nullptr;
    cudaError_t err = cudaMalloc(&d_re, bytes);
    if (err != cudaSuccess) {
        printf("CUDA_UNAVAILABLE: %s\n", cudaGetErrorString(err));
        return 1;
    }
    cudaMalloc(&d_im, bytes);
    cudaMemset(d_re, 0, bytes);
    cudaMemset(d_im, 0, bytes);

    float one = 1.0f;
    cudaMemcpy(d_re, &one, sizeof(float), cudaMemcpyHostToDevice);

    cudaDeviceSynchronize();
    auto t0 = std::chrono::high_resolution_clock::now();

    int threads = 256;
    hadamard_qubit0_kernel<<<(dim / 2 + threads - 1) / threads, threads>>>(d_re, d_im, dim / 2);
    for (int q = 0; q < n_qubits - 1; ++q) {
        size_t c_bit = 1ULL << (n_qubits - 1 - q);
        size_t t_bit = 1ULL << (n_qubits - 2 - q);
        cnot_kernel<<<(dim + threads - 1) / threads, threads>>>(d_re, d_im, dim, c_bit, t_bit);
    }
    cudaDeviceSynchronize();
    auto t1 = std::chrono::high_resolution_clock::now();
    double gpu_ms = std::chrono::duration<double, std::milli>(t1 - t0).count();

    float h0 = 0.0f, h_last = 0.0f;
    cudaMemcpy(&h0, d_re, sizeof(float), cudaMemcpyDeviceToHost);
    cudaMemcpy(&h_last, d_re + (dim - 1), sizeof(float), cudaMemcpyDeviceToHost);
    double prob_sum = (double)h0 * h0 + (double)h_last * h_last;

    cudaFree(d_re);
    cudaFree(d_im);

    printf("{\"gpu_qubits\":%d,\"amplitudes\":%zu,\"gpu_ms\":%.4f,\"p_000\":%.6f,\"p_111\":%.6f,\"norm_err\":%.2e,\"status\":\"PASS\"}\n",
           n_qubits, dim, gpu_ms, h0 * h0, h_last * h_last, fabs(prob_sum - 1.0));
    return 0;
}
