# Matara Product Development

A Floor that works on Matara's own code.

Build its Workbench image, then start the stack with it:

```sh
task floors:matara-product-dev:build_image
STACK_OVERRIDES=$PWD/floors/matara-product-dev/workbench/stack-overrides.sh task up
```
