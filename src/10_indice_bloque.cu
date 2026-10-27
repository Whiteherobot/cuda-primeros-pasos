
#include <cstdio> // Permite imprimir los resultados.
#include "book.h" // Incluye las utilidades comunes.

#define N 4 // Define cuatro elementos y cuatro bloques.

__global__ void add(const int *a, const int *b, int *c) { // Suma un elemento por bloque.
    int tid = blockIdx.x; // Obtiene el índice del bloque.
    if (tid < N) c[tid] = a[tid] + b[tid]; // Suma el elemento correspondiente.
}

int main() { // Punto de entrada del programa.
    int a[N], b[N], c[N]; // Declara los arreglos de la CPU.
    int *dev_a, *dev_b, *dev_c; // Declara los punteros de la GPU.

    cudaMalloc(reinterpret_cast<void **>(&dev_a), N * sizeof(int)); // Reserva a en la GPU.
    cudaMalloc(reinterpret_cast<void **>(&dev_b), N * sizeof(int)); // Reserva b en la GPU.
    cudaMalloc(reinterpret_cast<void **>(&dev_c), N * sizeof(int)); // Reserva c en la GPU.

    for (int i = 0; i < N; ++i) { // Inicializa los arreglos.
        a[i] = i + 1; // Guarda 1, 2, 3 y 4 en a.
        b[i] = (i + 1) * 10; // Guarda 10, 20, 30 y 40 en b.
    }

    cudaMemcpy(dev_a, a, N * sizeof(int), cudaMemcpyHostToDevice); // Copia a a la GPU.
    cudaMemcpy(dev_b, b, N * sizeof(int), cudaMemcpyHostToDevice); // Copia b a la GPU.

    add<<<N, 1>>>(dev_a, dev_b, dev_c); // Lanza cuatro bloques con un hilo cada uno.

    cudaMemcpy(c, dev_c, N * sizeof(int), cudaMemcpyDeviceToHost); // Copia c a la CPU.

    for (int i = 0; i < N; ++i) { // Recorre los resultados.
        std::printf("Bloque %d: %d + %d = %d\n", i, a[i], b[i], c[i]); // Imprime cada suma.
    }

    cudaFree(dev_a); // Libera a en la GPU.
    cudaFree(dev_b); // Libera b en la GPU.
    cudaFree(dev_c); // Libera c en la GPU.

    return 0; // Indica que terminó correctamente.
}
