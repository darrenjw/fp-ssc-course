JAX splittable random numbers hands on
================
Darren Wilkinson

## Basics

Call Python REPL (`python` or `python3`) and start messing around with
splittable random numbers in JAX.

``` python
import numpy as np
import scipy as sp
import scipy.stats

import jax
from jax import grad, jit
import jax.numpy as jnp
import jax.scipy as jsp
import jax.lax as jl
import jax.random as jr

k0 = jr.PRNGKey(42)

[k1, k2] = jr.split(k0)

k0
```

    Array([ 0, 42], dtype=uint32)

``` python
k1
```

    Array([1832780943,  270669613], dtype=uint32)

``` python
k2
```

    Array([  64467757, 2916123636], dtype=uint32)

``` python
jr.uniform(k0)
```

    Array(0.48870957, dtype=float32)

``` python
jr.uniform(k0)
```

    Array(0.48870957, dtype=float32)

``` python
jr.uniform(k0)
```

    Array(0.48870957, dtype=float32)

``` python
jr.uniform(k1)
```

    Array(0.5302608, dtype=float32)

``` python
jr.uniform(k2)
```

    Array(0.72766423, dtype=float32)

Note that we don’t just have to split the key into two.

``` python
[k3, k4, k5] = jr.split(k2, 3)

k3
```

    Array([3187376881,  129218101], dtype=uint32)

``` python
k4
```

    Array([2350016172, 1168365246], dtype=uint32)

``` python
k5
```

    Array([257214496, 567757975], dtype=uint32)

``` python
keys = jr.split(k5, 8)

keys
```

    Array([[1947781898, 2716441553],
           [3675673542,  293195829],
           [3357936569,  724965092],
           [ 743467472,  123583966],
           [ 716492151, 1561334619],
           [4126671506, 3047465788],
           [3972694411, 1832522992],
           [2998256656, 1543696339]], dtype=uint32)

It can sometimes be convenient to split a key into an *array* of keys
and then *map* or *fold* a random function over the array.

``` python
jnp.sum(jl.map(jr.uniform, keys))
```

    Array(5.1394143, dtype=float32)

If we really just want to “advance” the key, we can do that too.

``` python
jr.split(k5, 1)
```

    Array([[1947781898, 2716441553]], dtype=uint32)

## Probability distributions

`jr.uniform` is used to generate a $U(0,1)$, and `jr.normal` generates
from a standard normal, $N(0,1)$.

``` python
jl.map(jr.normal, keys)
```

    Array([ 0.4919327 , -0.5672781 ,  0.6835852 ,  0.06977609, -0.09239823,
            1.9257509 ,  1.2384785 ,  0.14206596], dtype=float32)

There are other commonly encountered random variables available for
sampling.

``` python
jr.exponential(k5)
```

    Array(1.8061428, dtype=float32)

``` python
jr.poisson(k5, 10.0)
```

    Array(8, dtype=int32)

``` python
jr.poisson(k5, 10.0, [10])
```

    Array([ 8,  9,  9,  9, 14, 16,  8,  6, 14, 19], dtype=int32)

## Random functions

Suppose that you want to define your own random function. Here we will
define our own function for sampling exponentials.

``` python
def rexp(rate, key):
  return jnp.log1p(-jr.uniform(key)) / (-rate)
```

Notice how we have made the key the final input parameter. This is
because of currying. We can call the function directly:

``` python
rexp(10.0, k5)
```

    Array(0.18061428, dtype=float32)

But we can also create a particular random variable:

``` python
from functools import partial

my_rexp = partial(rexp, 20.0)
```

and then use this partially applied function with multiple keys.

``` python
jl.map(my_rexp, keys)
```

    Array([0.0583365 , 0.016792  , 0.06989434, 0.03751912, 0.03110563,
           0.18047057, 0.11138809, 0.0406513 ], dtype=float32)

This is why you might want to make the key the final input parameter.

## Exercise

Write a function to simulate a 1d [random
walk](https://en.wikipedia.org/wiki/Random_walk).
