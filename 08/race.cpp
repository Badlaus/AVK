#include <thread>

volatile bool ready = false;
volatile bool done = false;

void reader()
{
    while (!ready) {}
    done = true;
}

void writer()
{
    ready = true;
    while (!done) {}
}

int main()
{
    std::thread t1(reader);
    std::thread t2(writer);

    t1.join();
    t2.join();

    return 0;
}
