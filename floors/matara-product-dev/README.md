# Matara Product Development

A Floor that works on Matara's own code.

The `ponytail` and `ponytail-review` Skills are unchanged copies from [DietrichGebert/ponytail](https://github.com/DietrichGebert/ponytail) (MIT) at commit `c01848810e995f356b91dfcf5d1d24fa8c5dda67`.

Build its Workbench image, then start the stack with it:

```sh
task floors:matara-product-dev:build_image
STACK_OVERRIDES=$PWD/floors/matara-product-dev/workbench/stack-overrides.sh task up
```
