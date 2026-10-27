
#include <cstdio> // Permite imprimir los resultados.
#include "book.h" // Incluye las utilidades comunes.

#define N 10 // Define la cantidad de elementos.

void add(const int *a, const int *b, int *c) { // Suma los arreglos en la CPU.
    int tid = 0; // Comienza en el primer índice.
    while (tid < N) { // Recorre todos los elementos.
        c[tid] = a[tid] + b[tid]; // Suma los elementos correspondientes.
        tid += 1; // Avanza al siguiente índice.
    }
}

int main() { // Punto de entrada del programa.
    int a[N], b[N], c[N]; // Declara los arreglos en la CPU.

    for (int i = 0; i < N; ++i) { // Inicializa los arreglos.
        a[i] = -i; // Guarda el negativo del índice.
        b[i] = i * i; // Guarda el cuadrado del índice.
    }

    add(a, b, c); // Ejecuta la suma.

    for (int i = 0; i < N; ++i) { // Recorre los resultados.
        std::printf("%d + %d = %d\n", a[i], b[i], c[i]); // Imprime cada suma.
    }

    return 0; // Indica que terminó correctamente.
}
