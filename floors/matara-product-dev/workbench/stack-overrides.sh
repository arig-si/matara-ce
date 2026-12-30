eval "stack_$(declare -f offers_and_harnesses)"
offers_and_harnesses() { stack_offers_and_harnesses | sed 's|^\(    image: \).*|\1matara-product-dev-workbench:local|'; }
