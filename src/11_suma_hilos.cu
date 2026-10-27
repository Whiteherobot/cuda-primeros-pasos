
#include <cstdio> // Permite imprimir los resultados.
#include "book.h" // Incluye las utilidades comunes.

#define N 10 // Define la cantidad de elementos.

__global__ void add(const int *a, const int *b, int *c) { // Suma un elemento por hilo.
    int tid = threadIdx.x; // Obtiene el índice del hilo.
    if (tid < N) c[tid] = a[tid] + b[tid]; // Suma el elemento correspondiente.
}

int main() { // Punto de entrada del programa.
    int a[N], b[N], c[N]; // Declara los arreglos de la CPU.
    int *dev_a, *dev_b, *dev_c; // Declara los punteros de la GPU.

    cudaMalloc(reinterpret_cast<void **>(&dev_a), N * sizeof(int)); // Reserva a en la GPU.
    cudaMalloc(reinterpret_cast<void **>(&dev_b), N * sizeof(int)); // Reserva b en la GPU.
    cudaMalloc(reinterpret_cast<void **>(&dev_c), N * sizeof(int)); // Reserva c en la GPU.

    for (int i = 0; i < N; ++i) { // Inicializa los arreglos.
        a[i] = i; // Guarda el índice en a.
        b[i] = i * i; // Guarda el cuadrado del índice en b.
    }

    cudaMemcpy(dev_a, a, N * sizeof(int), cudaMemcpyHostToDevice); // Copia a a la GPU.
    cudaMemcpy(dev_b, b, N * sizeof(int), cudaMemcpyHostToDevice); // Copia b a la GPU.

    add<<<1, N>>>(dev_a, dev_b, dev_c); // Lanza un bloque con N hilos.

    cudaMemcpy(c, dev_c, N * sizeof(int), cudaMemcpyDeviceToHost); // Copia c a la CPU.

    for (int i = 0; i < N; ++i) { // Recorre los resultados.
        std::printf("%d + %d = %d\n", a[i], b[i], c[i]); // Imprime cada suma.
    }

    cudaFree(dev_a); // Libera a en la GPU.
    cudaFree(dev_b); // Libera b en la GPU.
    cudaFree(dev_c); // Libera c en la GPU.

    return 0; // Indica que terminó correctamente.
}
