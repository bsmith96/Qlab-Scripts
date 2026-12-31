#include <locale.h>
#include <wchar.h>
extern int Py_Main(int, wchar_t **);
extern wchar_t *Py_DecodeLocale(const char *, size_t *);
int main(int argc, char **argv) {
    setlocale(LC_ALL, "");
    wchar_t *args[argc + 1];
    for (int i = 0; i < argc; i++) {
        args[i] = Py_DecodeLocale(argv[i], NULL);
        if (!args[i]) return 1;
    }
    args[argc] = NULL;
    return Py_Main(argc, args);
}
