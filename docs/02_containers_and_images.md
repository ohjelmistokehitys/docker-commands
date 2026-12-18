# Containers and images

A container is an isolated process that runs using the host operating system's
kernel. It is packaged with the application and its required files so that it
can run consistently across compatible environments.

A container image is the read-only template used to create containers. Images
are built from layers, which can be reused and cached. A running container adds
its own writable layer; changes made there are generally separate from the
image and may not persist after the container is removed.

Containers are useful for packaging and running services consistently, but they
are not virtual machines: they share the host kernel, and isolation depends on
the container runtime and its configuration. Use trusted images, keep them
updated, and avoid giving a container more permissions or data access than it
needs.

Further reading: [Docker: What is a container?](https://docs.docker.com/get-started/docker-concepts/the-basics/what-is-a-container/)
