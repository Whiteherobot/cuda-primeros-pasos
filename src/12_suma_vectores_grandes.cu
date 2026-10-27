
#include <cstdio> // Permite imprimir la verificación.
#include "book.h" // Incluye las utilidades comunes.

#define N (33 * 1024) // Define la cantidad de elementos.

__global__ void add(const int *a, const int *b, int *c) { // Suma varios elementos por hilo.
    int tid = threadIdx.x + blockIdx.x * blockDim.x; // Calcula el índice global inicial.
    int salto = blockDim.x * gridDim.x; // Calcula el avance entre elementos.

    while (tid < N) { // Recorre mientras el índice sea válido.
        c[tid] = a[tid] + b[tid]; // Suma los elementos correspondientes.
        tid += salto; // Salta al siguiente elemento del mismo hilo.
    }
}

int main() { // Punto de entrada del programa.
    int a[N], b[N], c[N]; // Declara los vectores en la CPU.
    int *dev_a, *dev_b, *dev_c; // Declara los punteros de la GPU.

    cudaMalloc(reinterpret_cast<void **>(&dev_a), N * sizeof(int)); // Reserva a en la GPU.
    cudaMalloc(reinterpret_cast<void **>(&dev_b), N * sizeof(int)); // Reserva b en la GPU.
    cudaMalloc(reinterpret_cast<void **>(&dev_c), N * sizeof(int)); // Reserva c en la GPU.

    for (int i = 0; i < N; ++i) { // Inicializa los vectores.
        a[i] = i; // Guarda el índice en a.
        b[i] = i * i; // Guarda el cuadrado del índice en b.
    }

    cudaMemcpy(dev_a, a, N * sizeof(int), cudaMemcpyHostToDevice); // Copia a a la GPU.
    cudaMemcpy(dev_b, b, N * sizeof(int), cudaMemcpyHostToDevice); // Copia b a la GPU.

    add<<<128, 128>>>(dev_a, dev_b, dev_c); // Lanza 128 bloques con 128 hilos.

    cudaMemcpy(c, dev_c, N * sizeof(int), cudaMemcpyDeviceToHost); // Copia c a la CPU.

    bool correcto = true; // Supone que todas las sumas son correctas.
    for (int i = 0; i < N; ++i) { // Recorre el vector para verificarlo.
        if (c[i] != a[i] + b[i]) { // Compara cada resultado con la suma esperada.
            std::printf("Error en %d: %d + %d != %d\n", i, a[i], b[i], c[i]); // Muestra el error.
            correcto = false; // Marca la verificación como fallida.
        }
    }

    if (correcto) std::printf("we did it!\n"); // Confirma que la suma fue correcta.

    cudaFree(dev_a); // Libera a en la GPU.
    cudaFree(dev_b); // Libera b en la GPU.
    cudaFree(dev_c); // Libera c en la GPU.

    return correcto ? 0 : 1; // Devuelve éxito solo si la verificación pasó.
}
