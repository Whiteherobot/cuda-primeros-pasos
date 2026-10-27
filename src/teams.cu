#include <cstdio> // Permite imprimir los resultados.
#include "book.h" // Incluye las utilidades comunes.

#define N 8 // Define la cantidad de números.

__global__ void es_primo(const int *a, int *b) { // Cada bloque analiza un número.
    int tid = blockIdx.x; // Obtiene el índice del bloque.
    if (tid >= N) return; // Evita acceder fuera del arreglo.

    int numero = a[tid]; // Obtiene el número asignado al bloque.
    b[tid] = 1; // Supone inicialmente que es primo.

    if (numero < 2) { // Los números menores que 2 no son primos.
        b[tid] = 0; // Marca el número como no primo.
        return; // Termina este bloque.
    }

    for (int divisor = 2; divisor * divisor <= numero; ++divisor) { // Prueba divisores hasta la raíz.
        if (numero % divisor == 0) { // Comprueba si la división es exacta.
            b[tid] = 0; // Marca el número como no primo.
            break; // Deja de buscar divisores.
        }
    }
} 

int main() { // Punto de entrada del programa.
    int a[N] = {2, 15, 17, 1, 23, 49, 0, -7}; // Números que se analizarán.
    int b[N] = {}; // Resultados: 1 primo, 0 no primo.
    int *dev_a, *dev_b; // Punteros para la memoria de la GPU.

    cudaMalloc(reinterpret_cast<void **>(&dev_a), N * sizeof(int)); // Reserva a en la GPU.
    cudaMalloc(reinterpret_cast<void **>(&dev_b), N * sizeof(int)); // Reserva b en la GPU.

    cudaMemcpy(dev_a, a, N * sizeof(int), cudaMemcpyHostToDevice); // Copia a a la GPU.

    es_primo<<<N, 1>>>(dev_a, dev_b); // Lanza N bloques con un hilo cada uno.

    cudaMemcpy(b, dev_b, N * sizeof(int), cudaMemcpyDeviceToHost); // Copia los resultados a la CPU.

    std::printf("\nSalida:  "); // Imprime la etiqueta de los resultados.
    for (int i = 0; i < N; ++i) { // Recorre el arreglo de resultados.
        std::printf("%d ", b[i]); // Imprime 1 o 0 para cada número.
    }

    cudaFree(dev_a); // Libera a en la GPU.
    cudaFree(dev_b); // Libera b en la GPU.

    return 0; // Indica que terminó correctamente.
} 
