#!/bin/bash
# Stage 7A: book-and-magnifier logo and app icon, split login screen with Login/Register tabs
# and show/hide password, Home screen with "Welcome to SEARCH IT" and Popular Topics tiles.
set -e
cd "$(dirname "$0")"
A=android
D=$A/src/org/searchit/mobile
[ -f "$D/MainActivity.java" ] || { echo "Run the earlier stages first"; exit 1; }
mkdir -p $A/res/drawable-nodpi

base64 -d > $A/res/drawable-nodpi/ic_fg.png <<'EOF'
iVBORw0KGgoAAAANSUhEUgAAAbAAAAGwCAYAAADITjAqAABTNUlEQVR4Xu3dC5wkZXkv/ud937p0
z95YFTGKxwQBcRchyRFINOqif7zlck6iMxp1jTdASYwxBhGJmelolOjxaA5RA4iXIMTMeMk5f6Px
mMhqYgzeMe5qEI1GggrI3manu27vcz7PW10z3TPdXT23na7Z3/fjCuxM36q66lfP+771vkQAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAACwfGr5DwHog3n53yelGNuzwrDPYQN5G/ja
MPJYTU6SOrA7v9DZdXL+z31EtGcP2a63P0XUUKr774bCapK7L6QOzJAqXuvAPeQCbtd+4kZD/h2B
t75673PZD7IPZD8XGop4JRcgk5OsO5+n/e+a9uTPjH0Ow1r+FTNsPsxqfGZG333yuJJzSBFQyw2k
8en7dviJ1v7YDk7mDg/8brnf8Und/Cvq4HI26CSzpn2kiyB94D0zPDM+bldyIj2htff5rv3jqggO
2kPL3uevuYl3NmPiOBi8v4OxHRzPHVbZrLXXXXq/w8vZ9p37PA+4GZ4eH7cK1fsJDwF2QmG5Zqbx
GdJ3n0zqgfcQz0xIJdW7qhmfZlM7ic5UNn1QfCT1tFYXKKU8ZrtDG32uzZiVq56k8FJGKbVL/kl5
0dRlyRdNaimtiC3fwWxnldIk/2E8o7KMv0ek/kMpTq3lW4MxL1Xk/ejIHN0+M6GyXrtMrur37SEt
ASwnOIRahyKsTh7Pd8M+so1G72pZ9vmDPTrT6vRBdi71mNQFipWnmP+L9tVPp0nGSnYcWVKktyqt
TmfbuxW4a5/LV8Q9jDMmPkDEmc6vQ1i+OWztbaz0Yc2cppZvHZN9rr0f/Xvaf5/LQ8enSUu1LlXb
9DhZ5V4UVfqJAgG2WTGryam8+W8hrHqf/J/zMd6pornTyfMfq5h22CTzSanzSalTlaEzTRAYOSUY
P99YzEScLg2oLLbE0qrUee6U00n7z2LyPMY37rzWSbJM/kjIZWl+3kvjOOOMbmfiOxWpW42vUib+
D87UN/jIsW+//4U7Dy3dlayecAuZEyrUFoVV40LKep3QX/HegyfF9S1naM1nG63+S5awZy3LBcqp
StGZfhgY2f5GOhmUXFvkfwqyy+S/s7Tn9cTCd2BJtinyfE150CzQsr/bf5cl5H6eRnFGTLcz853M
/AXPMwkTHc6y5HNjO8fuuLpP9S4hLKG2+x7i/dL0PLWypk4YfQiwTSPvu3BVSJ8rbDmwd55MOw/f
2zrXGPWLRPo00nw2WT5daW9nMGbmt4ZNiWxGlMWxnKmKU5f7Z/tLM//dmf8Xzi+pF+v7JZMqzPWb
LTnLsYRb+3HuOZXS2gQBaUPuj/uhJUpblrIkuVcZs19r+iozf58T+lx9q3/Hu3qe4PJQc9XnuJQR
Fb9ad4GVVyH9wuo1H+Odh2eT0zXRY1mphymmn2Ob7dbGf4Bf0/MXC7K/i33Otnufy/bOq+1c/i8u
xgbv845d23Exs6SvVK6JOr5b8/vc8zv2efsV4zlL1qYHtdF3WEvfUMTfzTj7vLejdtsPWnSwV5Xu
+t32kDQ/W/Slbh59zy0w+iYnJ/WB3VOuwvrMhaqrJhr/FO/Qs7Td6PQ8RXROlqaP0sY8ktg+WHvh
Di9sX1Wn+VU0Z4kUT1lxkiHl2mFcMZRfD7ctyppBX6CBX66FgOqr+/Eu02SYo/yLG+6opBVLkdZe
oIyvSbeHJMVzmbRQHVSK7lBaf04xfz/tE2oS6vIGdu2f4kajsYJBKMdfsd/llRefrF/2Md5JElaa
HsusHkbWPpaITlfKzF+gyMVJlliyaSzbVD5zER6yPSXSu/d5h7ITRsfFTE/L+r5wXuyr4p9FeCoy
2vjKeNpdzMiXNI3lM8WHldJ3sbXf1Fr/K2n6OpP3Rd/QkT+dUF39bpOT7O3eLRVadfY7LDXo+wQj
yjWRjBN3DrIYZza1v6UzM06ezpaeZjN7riYa88fCMTnIXUXl/mRkbWIVk827C5QiGRgh/1xkyV9s
WHj1+OJ2vheJNEVWgi3/SGSM8ZX2zHyzp4Qau1DTdyhNn8my5KNBWP/adb+m5opnL5qeBvURbZSi
gpC+ns7QuuT/8JiJmj+r2P91YnoCWTsfVrIxbJJfoNj2BYrbPnmbolaL9rnb3wNuaig7WaxpeLl2
y4WtvfS76Gp0yyrf60ouZLSvJdSk2dN1qWZE0Vws+3fOGHWbUvoTSpmPP/rZdPuEWmhOl0EiMvK1
X/8qjK4l3wsYbXKSLQ60536cT2VL55NNH8fWPoWIz/THQiMHrvRHyRHMNsvYEqt2ReWurhefuYa5
shnV8OoXui7UlGV3ostDTRlfee1QS5pSeGQ/yBL7d34QfsgyHXj3M9SdxdPNDwrZsCanvEl4odlr
YdDFyz/Mp5KiXUkUPdN4+qlM5qFBqF3fkbtAyRL51O2wkl3OLqxKq5+qhNeAfS7DlOYrNvkGGGO0
MuT5ylVr0VwsfYK3kzafNFr/I6X0hTfvzfd757EF1YAAq4z8hCajx5710eaTjO//rk2zPX4t2C5X
m5k0oeT9VamE1UJ/1BCVVb8TQqFq4dVPHmZyxS7VpzF+TZkgH5SSRfFRVuqjxtBXKbN/d90za9/q
fJon3MJev77FteQqLSLdaHQ3CV/yodZZvtJPZUs/R5Z/3QTBtoX93pLPJYEl413cBUrneyo7yCtV
eZV9Vxd9Z1X7CsaNf5TmSKU9L/DJ8/Mm9CRKjmhj9qWp/V//c6//D7L90UdWHWXfbRgFMqKQSEmT
4W9+pPk2U6v9nmv3byWuwnJ9BSo/ecnZq1/wiLIdXplmw2FPZG29mreYWJpSXZeaMb72a567Sm8d
jSNl1D8pRX/nhf7f3vvLdPtMu8mp6DMbdPvB8uXDweVxRXU9zWxu+SidSVnyy2TpqWz5l2rbglAG
WSStVKosq/KbGGSf9xxIMfT+rnrltVj78/T+rrf7UvOLGKW0MUHdc4NXkih++1ufH75SmhQbcqFT
9QE+J4Cy8xlsuPzkJie2Z320dV19R3hx61AkbYMSR119V107s8dJqWxnn0jhtaRCyaszd5Wutfa8
Wj76LZ6LMqXMv2lFn0jIvu89zwi/UTx28hb2VtNfVvRrNToG4Lz0g9HZyugXENPT2GaPCLeERk6u
aSsma23qKiyifL+XDIQZan+fUOG1oOMqj9mylfsQx04KzNzh5Pq3Pj+4JG9O7H+PJIyGsu84bLCi
Xf5ZH5p7W/1+9d9rHmwlSskUYAOaiRBe83pVXkvCa+klvGtmdGEmQ0H8gPwaUTQbR0qrTyrLHw62
fv+vr3n6mZE8dKEq632f3WKLf//lH789TGcf9iyl1DOs5aeEW4IwackAjJhYmoRds6BUaN3VdWmf
1gCbutmw7HP35C5g0i3bQ3/2vtbb/+eL6q9En9joG7SvYYMVB9BvfmTuCaZe25c245RIhn0jvETZ
l3dl4bU4/PImJ7JklQzYrwdu6yfN9Fva0x8jTt//F0VVJk29+8hM7aFs8TRHzKym9pFp7KGsaJqS
akt73m9xZn/Fr3tnyQvFMi+TVFrtJuHF+9pB5dXjmiP/q5WFV5vsJFJZUAu8pNXc85bfGvsMQmy0
YTLfESZD5eWkmH24OeW5YcVyfCG8yk5UXT/v00Q26ETX/fwuivIKiC3Hx1ruXjEvqJ3lh3RWdIx/
99IPpX9Hiv/8WqU+1SBKG/NV2Uz72zUuzyKDLNy9er89nVzESv2OzdKn+jUdJC1N0Wwrn9JChoMr
1f+4RHitU3jlo1/YyjFGlLGeYuYnTg28sQA2WtlxDBtFRqM1lN37kdaZqTH7OcuK+Sfmoc+rt7Wp
vIqr8qWvIc8vA0DcaMZ2VeZuDk7TfzZGfTSOmjfe8JxtP+585ItvPnpK4Nf3sowg9LzHyE3X8Vze
RCihVQzEGHhAIrzWJbyWzsWiZH7GzGTZ7qt/q3Z7PjJxJSstwHpDBTaixneTkuv3jNS5Xuh5ybFU
mp7m53pCeG1ceOWFkgygWajK5F6roFZ/jBfQY9gGf/CyjySfsFH6fvldHXq/xal9WlA3p8jtDnGr
ySpy84jI/VnzxyDCq2SfLrYGzYY9JxKz1vr10EuO2XOJ6PZiOSEYPQiwEVWsh5WyPdvP53efXy0S
4bWx4dXN3XVn5P+SVssmLbLG80/xAvOCJFUvkN/1fENJmlHzSEuaELXM60hECxNPlvXnofI6TpVX
Tm6GNjIC1dDZcmdDcSzC6EGAjTglQ6Y7TnAIr1EKr9z8PnFrwpC2acKto0mmmIz8MJJ/J5LlZnoe
b6i8SvbpYutVeXVoj9Lse38djAYE2IhTpH6SD4NbdLcqhsrPOx59Xv30Dh830saNu3E/d7c9LPMk
LVB5LXU8wotlAg+3A34y4qeHEx4CbEQVy6pro78iAwSKc2FxYlus94m0x0m+sIzpoXpqzzHY+Txu
Hroeo7b6vzc3slIv6YfoGGk59Oda9WjD3hPZrmZY9tDvvZdRDK+FaZk6PlvP5XAWcfs5/+rOz3a/
+FcWRtf23W7HI7za71HWoTOsvyLvsjgWYfQgwEaczZTX1Vly3CqvheVL2pOjtkffSbMKk8z8XZxz
3EHvFj80yq3VNSg4O1m5Wbd7QUR5VZkmKb93191M7MxPRtyxvMvoVV4LIVjN8Mr3uW4vXzL/XXOD
VZi08WWIf9dnM54xiyeyWvLZO76zMtG0Td3uXbiWKvZ5/tyyqkC+z2XW/HxuNLk0ahez/ZVu8z4X
OYXFj09t7yZfGB0IsBGn3bq4besRXu1Z24uKSpbZyANDaz8IXCAV62y5xaPyapCSZqtJpFpy76dc
XyujKYuTH6XMP8rXsrD9OxDaPyfSW3WxJH1+j5ucP2vBWL0u4WY8yledl9eVE1/ClKWJDD13S8HI
X7f/KVVc1z1ypSezzv2+zO26mgqhfWLu73hUXlJJuYmoSG4FEAv73PNl0v75FZJlxjLZ5/Kh42ar
qUm1ZBJGmYdRGUVxlN6h2M7mTyEDKzu5a512GuVVmFLqQcqoB0mI5ZNOu/VQamG9VpfflX3uvh7F
PpdptKL2Ps/Le/ee81xbWAao7z4pXr7HPu7U6/Fa9/pmwChBgFWFHICLjrLSg3bxZ5PnaK+d5U4C
MoxbTlieLJ+Vn2tk/ah8lvM4s3F8e0b5cu7G81Jrs0OK+Tbte8p4/O14Lpol2kH+GPGYT+reuZkj
MxMTvdeY70MWYJxLiJM5+TiHKdDBVrbpGbaZcqzVuZ4xJ1lrDTFfQKTOUpoeHIQ1IydWOdm5meSL
ZURskt+b5aZdchfwPTfRiRdeCxPYyqTPUkl5nqwuIyMi8+0n/0yjOMvS5K4s4W+RUrdqrTObZodI
8W0m8FTg8bebNt/nQUJc16Sufp46uJxDSGa2ePgYbW/eQxwF+T6v62BrxukZdi7lyKhzPc+clCWp
p5Q+n0idqhWd6ddCk1f5Mg9k/p6z1BbrnBULkfZe124F4QXVgACrgmVWCD2v8otmGc9XfmhMPh2S
W0P+YJZkd9hMfy7Lsu8zm9tqWz3y/eBHRxK6fbmL/MlM3sNu0oYiftevLDkBygnxB+3nuKXzuV45
zfUjmn6aFT0onWv5qVLns6aHG60vIOKf8oLaSbICvdxrlcbuJmE5seX3W7XHwJwo4VXcaF0M2w+C
QHk+6dSd+ONDNrM/zBJ7K1v6Tsb8hVq9lqha8COT0vfeNqGaw+5DKb4npfqdInJ/+mn/vJHPSLI4
9Prucwm8n8noTKXpQdGslP/ZuZ7nPyzj9LFk1ela+zvDunYXNEksgda1MHnv+7w6lF0EwmhDgI06
OR797jdZdtAN6IOwxPa+LLafI+L/bVl9Y/sDgzve9bj+V9ESSPv2kd5DRPuI6IH35FG4az9xY2pR
tCqSE1RxNTwcaczqMDlFqrhxtOv+mz1kG8qdWL/Z/iP+r/yfnOR2nkw70x+1zuVYP01p/XSl+Uw/
rBlt8kBLopYka74mVDGj+6A5JRcZ5WZDV2C1Jx9u1+naD2taKixpgsuiKMuy9PYsth/PrP1E7dTa
bT+4hw7OPLv35MPuImTfQgtwMYhh8T53L6YUy4WI21wyh9Yg7ueuzbBre5bscwm8zn0+f1Hzmo/x
zuRgcnrS4rNJ0X8jto8lovvNN4mi8tr0+h6XsLGKSUSf86HkQlP3Pp00W1YpJWt+DdSv2VB7vrJZ
eojJ/uzNzxz7fveTsHrCLfmNtV0B1XANjSWngeNIJstdFHBycl1cJcq2e8AYnZnZ9KHpXPKLSutn
eH7wKOPldZj06chaaja/XJf7s3q3NbaNanjlXVmUaWU8L/Slec31WWUpU5bE/2qt/XAw5n+eyfvB
XenSalq2k1wkLAmokVoHK1/IteuiZh9RoyELeHZ/Ny9799zDxkLzNaW8k2RV6q618Ya9IMlb2W1Y
C3XcSp/4lhf4t2BC39GFCqxCVhReHaTXOzx07D65wv7Yl8mc9t0ZOzM+Lr3p/JkL84lmR5pc7fec
XDUfkjA+Q/ru/aRmJtxqxsVV+/8dn+Y33I+T/5qlehcxn5ul9ufI2l+sbasFSYvJJi3LMhy8o6lx
VMNroWlQrklqOgiV1zzaitOYP2+t/qpidVtG9sCPvfDLi4N9cpK9A7uJp8ddP+H84pldyqqo405x
fiG1lOT3xMyM/v8Ojuu7LqHsBzfce1/dbmeZcM1FW58DpvQ4KvsFGBkIsIooO6YGNBs67dF6dHS7
77tmPmb+8qMnRqe6WhU3BlHmfm8PIFm4apcKo71g5BeI3B/nkpuOnJVG3rMV0YuDev1U7ZFOpe8s
aklV4/qOFs/8P2+I+5GKbd5XyWjDLguLbbqmQS+Q2T5kwE16Z9yiG1KVfPC639z+rcWvJQtuSnXl
mv4a8scFe+l3qSraS9Zk0ywLUip+5fWHXGO7fNfdcq89Psgwx5Ebxr9JjozNDgFWAcMcdN0nvO7/
7Hy8n5wIh+biq3ZZ1XpG371/3G2KPUS28VwlJ/yp59547//cWttxYZbqPWyzJ/thbZf2yKStlDhL
M3dztpsSKl8BubDsfdJpmKHyefugTEelZJioX/OMm/E+SQ5YNv9XpXYfpYdvuWbvA47IU7vVndvD
4Q/snuGZiXHbudLziSCU0axB/0861D5DeFUKAqzihqm8QPHMRFGdEX2mfcKXfpWbJpQEwP+WP+PM
5n4fSZ9IsfodIrsn2FLb7kZrtixlSSSrAcitS8vvh1xGeEkvFltm44fGr2nPja6L4iNZnO1TxH9+
97P9T8/kI/mc6Wk2+12F5QbPLG8AzQlkqPAa9uoERgYCrMIQXis3v74Ts5K+s137STWUa2L7lPx5
+Yf51DSl822W/Aox/3JtW/2BaST3xxULTy4sbdNp4IlyUOXFMkeFWyjT+KFbK+zuZE79LXn+x7Qf
fOGaZ6g7i9cp+rJmxslOdIQZ9DZwn3Q2NRYVNpoPKwMBVlEIrzWiFHf2nY1Pk5aVsBvKBYb8+Ygs
Rqlb+mVE9KzaltpZcndZ0oqWvIEVhxcRBfWakUVW0jj9VtKkv9Y2ftf/6lgUUwbeHJiRASpki74s
6K/YFwP3Sa/wgkpBgFUQwmu9LDQ1Tk5O6gO7p9ymvmFCyerKUy//OL8pncsmmO1e7ekn2jTTxb1k
Kw8vZm1MatNknyV9I231pq95unLpKMO35Z+79k9JoKJ5cBmkiCq7o35+n/WZKAAnx9GHfVQxCK/j
o9Fo2Pk7c9vNjO1guZGIbnzZB6M/D7eEv92ajVLdZ50vp6TZMKiHJm3F/3LNc2pPLj6ZBFc+1L33
jcaAygtyZRcpMEJWG15LHg/DkWbGCQkTVpPv5ZqMD0xs8iMZzrHyyisnw0KstYk85+Q0B/Ia8lrt
IeKwTMXtX4P2y6DKy+2TZb4mbBwEWEUgvEaBYvppSiVcZEbcge9oiKHy8/00bh59xTQuN5OP0Mwn
FXO4I3z6jcNAeG0uCLAKWE14yWOXPB5WTdZI67tdhwgvWHs7Sp4S4bX5IMCqZsBNyoshuDYAwmsk
Ibw2JwRYlSC8RhvCayQhvDYvBFhFDdVJvRhu0Fw/CK+RhPDa3BBgVbBofjaE1wjovCsL4TWSVhNe
g44xGB0IsIpZUXi14aBcQ3LktC8sVrtPsF/W3mrCC6oDAVYhKz5Roulw7UkFthaVF/bNmpsfedtn
2w46jkTZz2F0IMAqYrXhhYNy7a14n7RPkrjja+25fcKyqnLv5y7bZ+7nOFgqA1NJjTjZQWUHXV/L
WTQRlmXQlV/Z+a84ycI6GFDRDn0cYU2wykAFVmEDT5QIrw2B8BpNQ4dXu4KDakCAVRTCa/QgvEbT
ssOrbEfCyECAVRDCa/SUnfPQbLgxlh1eUCkIsIpBeI0ehNfomR+J2MeSfbaMWW5gdCDANosh+rzK
TrSwfGXbtKzyKns8rMxqKi/sk+pAgFXEwCtKhNdxN8zyyGXhBWsPldeJBQFWAattNsQV5dqTA6f0
Kr9kSDf2y/rptenRbLj5IMCqDJXXSCqrvBBcxx/Ca3NCgFUVwmskIbxGD8Jr80KAVRHCayQhvEYP
wmtzw1RSVdJu2C9rgir7Oaw9hNfoQXhtfgiwiikLp7Kfw9pbbXit+T5jVpNTpA7sJrXr5IWnP3DP
DO8aH186vmGKqPN3d99DPENE0+NklXtz1Zt2eLXhteb7BNYFAqwKinWnSo6qsoOueqehEafaIxFX
OIGsi4ZVf0RWk5PuafSB3cS79hM3lLKNfLWyVSne2ySzpn2kD9xDnIfaaH+TlgylX+ZNymVD8WF0
IMAqouxEV/pzWWKiIp+1KtxpXP702fil+6T4oMPcVNZhcnJSH9g95R4+M6GyRsO9i/lnueTa+3aE
Y2MPqdXDU5JmdI7yzM4stcYoOp+ZfPkqKOaitmLta5Ul9vuk6HvG+Mpae5vOkp9svV/9wIEWHWwo
lRXPLw+anGTpO9cHds/wzMS4HaUKrejUn98tKwgvTEZfHQiwChj6RNjHaF8vV5M7Ua5F5TXgObow
q/EZ0rvG8wqLqOF+PHkLe7P30JlM2fmU8eOJ6DSb2l1MfH/FpMMtIWmdr49lJYb65K0fEkmFL981
m2mymUezR5LDD7V016s+EP+AWH2emD5ra97XGhPqvs7AnJ5ms18qv4a8rxGygvCCakGAVVxpuA17
goQ1U7pPilcaYt9ItbN7N6kJpbIZIhdBL/8wnxrEdH7Gya8e+WFyATOdEdR9T45mlt9gJpulFDUj
S4psx+Cfvq3QrkBvj26VHGNFSmt/hxfoHdrQI7WhJ2cJURolP/mDm+KvKaU/YbT97M9r/ysTE65C
I2ZWEzOkZyakGtzAb16PynjofdIpXbOvBKwTBFiFlR6UQ5wgYW2V7pMhw0uCSwZWNNrhcPnf8LZs
Lr2QFb+YW/GFuhZsM8qnLCZKk4Ras1GmlDQNuuTQrppSyjX1FW+q73srgqvjF+RfOUs4se4580hQ
pI3x7+8F+kla05OSSNGXbHbg1Ten0yYzM0qpA9QOWanKJjYiyHp85/t+7raeAz5w7FQCAqyiSg9K
HIDHXek+GSK82v1LVDTH/c5NrbMC33tW2kpf4gXeqfIiSZRSPBdleVaxlqzSShn39MXAkkUGhVf7
YUsp1c7BhR9lacI2JdvuUjV+GO7yPJpKmsnrLv9A+mlN/I5a4H1iYkLF8qgNC7J+4TTMdimOHZwd
Rx52UQX1PRkVBy3C67gr3Scl4SXNb9d9mcylDZXIr/7uTHSOTtUrFNFzPd+EScQUNZtWudCSykqZ
/DnV8K+92BD3FS7+XHmmUfu1pUkxsmmLWCllgpq5SCm6qJVk37j8xuhtFB2ZmZhQR+Vlx6fZyICT
Je9hHQ29Tzp1bBOcHEcf9lHFlB6UCK/jrnSflISXdgWU23PJ734wOluzukplatwLPRM3Y2odbWak
5HdkOIbqGjwy9GuvQXj1eg7pKmu/CY6bkVRm5Ifh2UFgbsjUSa+74sbo9d+949sfmJlQ8eLqcj2t
aLsUx06fKhZGDwKsQkoPypLwKns8LF/ZNi0NL/kFpZqX3HTkAWOm9hZieo4f+kE0F1GWpNKvpZXW
efPgCIVXj++aIpVXhUkc2TQi9vzwp4OQbnj4I8565eU3Rm9s7FV/JZ9ivZsV3SYdsCt7/qzj2Bn0
WBgtmAuxIsoOKoTX8SXjxUv3SUnlJQMsksi1GP7XkP2vh3X/BTbjoHWs5ZrapFkuH9w+8uHVpV1R
mjRpcXO2lSllzg7C4OYrboo//qq/jM7ORy0qLiqytVRs837XcgivzQUBVgE9D7oOg8Kr7GoUVqbs
wCkLr7zwUsqmlrTxTjZe+FNzh5sZkWUZkNG9z0en2XA5F0rtVk+TRJGN5iLre/7TfGO+fMWN0dQl
l3zJl4Eqk5N83FqBEF6bT9lxCCOuLLzg+BsmvOYpIpsmnCUR502Fi2/VqmZ4dV1guSRTOmpGmU2z
oDYWTN7vcefecvl7Wmc0GiqVm7HXey8hvDYnBFiFIbxGz7LCqyClWHt432aovHppV5xGhlvOHYlS
L/Ae64fe51/9vmiicaFKZb5FGYm5HnsU4bV5IcAqCuE1elYUXm1LT7LVr7yWfDbXMeWi2ouORZm1
dP+wFvz1Fe+L3ibTY8lIzLXuF1u6XbunAOv5c6iMdS/dYe0hvEYPwqu3fttFaWXcTdFZyvUt4e9d
eWP6SD5qfrNxmTqYj1Jc/T1jCK/NDxVYxSC8Rg/Ca3nhVdDSNUZKt2ajJBwzT1Hb00++8vpD95Pw
khBbzZ5ebXj1fDyMHARYhaw2vHBQrj2E18rCq+u7qJR/TPrFPO+8sS1b/+VV1x47T0JspYM7eo68
XcZ9XjhOqgMBVgFu8qB+N7YMcT/S/O8MeA5YJplvvXhIn+066ER44vR5LdVru2jpF5trZVqZM+pb
w09KiMngjuVWYsVzd+2SIcMLt5xUDwJsxJV1Ug46SRbB5X4H4bWmZFInB+HVZTWhrrU2cbMlkxTv
lBC74troUatuTlxGeEH1IMAqbJjwGnSShfWByqv3dh1mu8i9cGkUZ1qbnaaub3rNO3mna07MV4Fe
HoTXprf8LwWMBITXBpO5pJa59hSaDYcLNqW0keZEP/Aepbemn3zNOw/tnJqSO8iWcZ8YwuuEgACr
IITXaBqmwliwWe/zWmpZ26VYzkRr05qLkvoW7zw1Vr9e7hGb2kfDjUxci/CS58CKzCMPAVYxCK/R
tKyTNMLLWbLNFlW0WkYnHo6Ssa3BM664oTnlZuwom3aqYz2v5e2TDj0qaxhNCLBNpKwDHdbH8k6U
qLyGCa9imypF/txskob1YPLV1zcvkhCTxTHL9uTy9smi8JJRv2UvACMBAVYRZUN8hwkvHJRrR7rA
ep6IO2xkn9cC6TpiJuZM/jBzKn+o/U/33+T+O2NiK79e9rm6fr6KARvzFj1H93ZTxNZqmzH7gbnx
yuuPnjIzTjKLfd9zlzy+XxE18BgoqreBvwSjpGyUNoyAsuNp2PDqd1DD8snZc3lX+cev8iKSfGXL
LOMhtDHGI89XRt6Cm+9+UYVh3W+T+2eWWmKbyGOtW5hYyUftPqWXfd+WtV0Ghlf7IkEpncZpVtsa
nhJbvpGUevKB6d4BtqzX7tSxTXCcVAcCrOJWczKB9bEhlVdeZrl1Nn2/pr1AupCIWsfizKbJwSTT
B5hsy1r6omZKO9teNKmHaY8elqV8itHqIToId/gB6TQhkgU3mW0qQSbTPrnPtsKb6sv6vJZutwUy
d2J0LErHtoUXXXlD87ffNKHeIU2JM0POmTjoudFkWF0IsApDeG0cltqkh+MdXi63iK02vqnVjJEI
S5LkziRWnzJa/SMpvjXNmnf92Qt3HirbWhIIu2q0c/ZQek4a0+NJ2Scrpc6vbQk9CbM0akmdInOQ
9OyD6rlBiipq8YsPUXl1aj/eRK3MGs+8/g/eO/vht4zTj6fypsSBRdOg94XwqjYEWEUhvDaWYo4X
v4PjG14uuqzxAhPUlIma8dE44r9Rij60xfr7GnvVkc73J31GB3bPqF0njy95mwfuId61n7iRVzP3
EtGn23+mrryRdyWt5OnMam8Q1s5RikzUbEnjpGT4fD/U0s/eUT2tTXi5lViyOLFj22o7syP2aqXU
C6bzpsS+ATbofSG8qg8BVkEIrw20pz1+w9ITbOb6wdzuOJ7hxWytdG7VtgQmjdK740i903Bww5uf
p+4stozMIbh/v3tbtjFFLOttlW81VlLPTcyQ3nUyqcYeyt6k1AEiOjA+zW87PU2fyJm6PAhrF8lH
jlutTMmU8ktWkV6H8CoqOa1NczbO/Jq398ob5t47MUGfnbzF3R+25K6tpfukA0YabgoIsIpBeG0c
aWJrKJX99o3NPUG9dlE0F8kijOa4hpe1WVCvGZulaRql77KZ94a3Pl/dLVulGF4uo/QmVMd6Wo1h
t5ni9nANqcSc9mg/3ZhQEhCfkj+v/UDyNEvqzfVttbOjY66PTLbDklGBa1Z5LQoeKT2NMTolM0Wk
LqR9tyz5gEv3ycrDa5yIZobdhHBcIcAqZC3Ca0eFPu+o2TVOfMm17GuKGopYBnj3uI5fn9GGzNY1
29W31UwSZ7falF/x1ucHt7ZDxpuaokxa2NZ6mzUarnKTcYpqfJq0a2p8nvrE+OQ3/uHhDz/zSuPr
q5Ty/SSKUllpuXj99QovIRcNUTOyQS3Y87r3JE9pvMj/ZOfnltde8vqFISqvgY+HkbLkqglG02rD
qzgoD4/mxxt57erL1rZGF9W2hI+P5qKMllRf6xVebI3nq7AW6qgZv/0L3zK/JOEl70nmB2w0lITH
wIEMq6dYRvxJoLnRf398dnz184MGx/ZCttm361tDT6pDFzCLX2xlAza6LZoeSjGxUopSzt6wOLxE
z40xZHhBdSDAKmC14QWrJ9WXOzFa+ypr5eS5+ES9PuFlrbV+EGil+WASxc966/PCV37mj3U6Pj3t
hpCvf3At5YauMyuZ1ulNLww+12yaX0iidLq+tWZIhuh3WofwcqQKa8U2rHk//7r3JRfKX8VG7nLr
A+G1KSHAqmIFMx6447zzirjPc8BgRfX1ir9K9gS12hPjZiRX/x0ny/ULryAMNZM9GDXjp7x1bzjt
5gJkq2YmJta8uXB5FBfTOr3tYnXfG5/nPytqJdePbQ88N9OHS/vuZ1xSmS3S8+cDJuZVzKy10Vma
TcpTBTU36cjSp0F4bVoIsCpYRXjN6/McUE468YVN0kuMJzeAuRuG29YnvJi5I7yip/yvF235ovS/
SWgMXp/7+JJqTAZ6yKjHq58fXNI8KiEWepxxV8CudXg5ri8sZt83v/SH72mdcezk7bNEi85pCK9N
DQE26vos6bCiEwIs3yRrWVDxd29qnWF879ejY3FH9bVe4WXZeFox2Z9E7fCSyuu6S1Wy/A+w/ly/
2Di5vrGrX5CHWG1rKP1zvfvEFllu5dVJXiOoezJB1u9f8zSKVecN5givTQ8BVkHLCi+pvFB9rdjk
nvwY0Uz/Lax7NWY3UCHvARvQvDXUSVp0LP+RcxMYWuN5KomTZ3dXXqNL+uKmO0Ismov/vrYlNGS7
K7GhtssytqsmMrFMEML0q5ffMPdTxBQXGbas4wQqCQFWMcs6KHsEF4bRL8/UHsrGp78RWLYvSGOZ
RclNbrtO4UUyMD+tbw1MPBc13v5b9b+/5Evsj2rltSSMlHIzekg/lErj56Wt5Mde4On2HI1rGl7z
fbtKqTSJrR8GD/G1/g1S6rCMTiwbkznMcYR7jEYfAqxChjno5vUIr7LHQzdpEpOT8oNapz3aD8Ld
SZxYxUovp0IYdD+S6Pq55UzmHZybjf/hbS+sNaaZzXWPHs1mw36kOVFm8njTxdt+nMTZXm1kTuGl
cbKaZsMlj3VpJvfl6ecQk1/WdFh2HLh32+P4gdGDAKuI0oOu83P0CS8ck8sj0ynJI7RST/ZCLeWR
K8EKy9onPfZP9z5jVr5RaZweSa29VM7I+yt6Gm0P7PDefHH9U3Erfkd9S2C4oylxTcPLXQQoLbPm
E/MvEPOpWRq7u5177e3SfYbwqhRUyRVQetANEV6wAntkYMK04YienCUSKTLtX/48y9onZeGVNx3a
Wt0zc0eiP73mBfXvyKCNhnLTN1WSzAxCxDpqHX5dy5hnmMCckqWZ1R0TAM8bss9r4DZnGX7YNYRj
iaH3WdkvwshABVZxCK91IjNcKGVPpV9+kNbm3DSSLMkXUSw7vy2r2dCFF1u/5uvWbPJvO8bC/yGh
KRPprtMnOy7yG6z36asvO+lglqRXhqEnf7O0EWCNwmvF+6TNPR5NFJWDAKswhNf6GZ/Jjw2bBOf5
oT/GNpOpo3q3S3VYbng5TG7YvOX0TY0JFdP4uDSBVf502pja4+4Rq22v3dyajb/lh76WsF7ryqvv
Nu8MpwEQXtWFAKsohNf6Kvq/KEv3yARFMlB7xSfKJUPlO7nqy0RzyXeyQ3d+ULrCZlR7yZaqkxDe
42ayjzOyb/UDt6BzvjVQecEaQIBVEMJr/cnweZn5glk9Lkvc2XbgsbKiyqvd9+X58tT2xmtecWY0
tU/Wtqp+9VWQ7SjZX0tqf9M6ltxjPE8GdMzHV9/tVtZUuwY3KaPyqj4EWMWsJrwGnSygg9zHJEuX
PPDQFlLqtCzl9s1fva00vNxJWmmTtNKYKbzJ/UWxYOYm4W5wnibduFTdazP7t0HoppAsnaGjbMBG
2Xd5qJ8PaKQtezyMBgRYhawmvGB4k+1xGrY59jN+4G3hNJXpMXqe03r+pSut8tfr+3P3O5yFNV9l
SfrV7d+h704y6+FWTq6WfDFIlqz+kM17wFxbYj8bHV44KVYH9lVFrDa8Bp4UoMuBmXxz+UynG0/7
+f1fS60qvHLsFgDR6kNu4ch9m/N4lCmmpFk0ybzPxs3kLt93gzl61j8bHV44TqoFAVYBqwkveSwO
yuUpBnBkKT/SDeCQ5ZcXWU14FftEkTJJbK1V6tPy9AfuWfo6m4E0I8qsJm95iTpKnH3BD7RsgyUX
BQgvWC4E2IiTO83nD+xlTg+F4FqZ+SDR9NPtuTe6NuVqw8uVXsTWBL6ySfoDw8G/Sb9bXqlsTsVF
gdLm07IBF3+V+27TfGMN/vkQF2llAzYGvj6MLARYhQ066HBArlyx+jIxnbG4oWstwsudcN29X4qs
5X9/6/PVMel324jVlY+X4qJAK/UNK/eEdyx7gvCClUKAVUGP+dmWHV6Y420lWp0PWqvwahcVrGVe
e8W3yX/vLi8yKk1mqZcPEEfJd5IkOaq1kQWVB99bh8oLSiDAKmjZ4QXDkymkiPhF775nG5F6hAyh
ZyWT7PUxxGjDfo/Nn1Qfkv/fv29zF81TU8WWah22GWdKySz1AyC8YAiYzLdiVhReQ5xkl23RxbO8
hCyjsfR5ZmhmfHxp384oT5WkFKvpQ75q0Q62nK/U0WvDD7Fd+4YXkcrcVL38dfn/zTqAoyDNo1Jw
XXodzd2fojs8Tz06Tt0WXLqJRiC80ARfDQiwCig6vFcTXkNph1IRRrv2kzqwm9wihTS18AwNGZW3
KIDa723oCWjlnqf2c2rakz93cRKX12sUV+wbFHRBIp+R0r6jOFcRXi62ZJEsiXXW9w61bzaBqSlS
1zVU8ofvbh3S+cT+PSf3LQuPoX6+9JkXwrRkW5b9HEYHAqwC+p5E28qat0TX7zCrJ+wjs2eSZeYH
on1kJUyKm2h7hlGje0O97GO8U07y8dxh9+sZaeNxbZfxlEnTfBUQr1ajtDk3Szq5Q/47iHdw/WRS
0Ry1Gko1289oFz+30349mQxW5tOjfe5vrQu24xRqrvLqZZXhlSdYcbe0OuGOQUt9zjsbXHnN72z0
F1fGCXfwVNFqKq/Fj9WpkmWT+DNE6Wc6gkIC45Jr/3PMPOTBYXaYjKHmbiJzmgn045jtw2ySESut
yI0r11vVbHx6YuVID93oOY9JezV/h9JEgZ9/rVwnhx+SzcxB6UlKgxbPHtXEGc9e9oHWt2W1Xsqy
21jpw4o5Zcu3BttraasZ/SiohT+sJcSNCXWYGh3DyxvUFWoHds+wa6I8TqG2ZuE1oEI4IY1KeLUv
LqAaEGAVVlZ5Lf65DN3WJ2+ffdlNh3ZaHZ5rjP5prfW5meVzbGbdsHE6Fm/VymoT1HcYLw8hmf7H
8xc2lGRYlmak3LR2C5K4ZbtO8OxmYFLa+Dvnf0sWHvTNTs+nh8rfae1f6HrOmMgtGmmJTMaZbUZH
5pjs73yg9TXPN59XbL9rmf+FWs0fNl6oDnWFGnWEmmuKnOGZCel3W11MqMU3MK9B5VW8o/n80lzZ
RStXShN1f+ZRC69BV4wwUhBgFbWs8JISyWZyPt8WHWp9mlT4iCCs3V9mmZCKScmPpBkwkbCSxkBD
adyyWeR6xXhpU5r0X7BecjOqkuqu3TTmuufzd2nTfDr3eTZhK31MeW51/kzLf2ptjNZmp3QUeYF+
kjb0JLkfKznWssqr3/eKm5P9xtBXme3Xkyzdb+L49j6h5kkf3ozcILzMCi32SdVa5HU1K5XcMFt2
3uuMU+n/kc1jlH1ARb+CyyYjEX/4YPZZRSfJ4BjJLdkmpdut5JXcz1fY59XdtL7sjwQbDAFWQcsK
rzY39ZzSflALHmMTS0nUslKRtde5ys8BMlzc5v/eFUYdL7jwr73fRc+TScdEuO1HzY/qW1IlulO7
ZZta9+ZsStJQ6eJQa2208R5gfP0E49ET3JtveZR55t5X/FWyXxF9VZP6Hhv7+V8k/8sTE2r+Sl+m
MpJBKa4fTeYdHIRZ8Q33JhzUDyulthfbqPcnzg36mfv5opOjPKdUuBGpc4joI/Prj21SMgJRrqOu
uPa+MaItp8v8yK43s2TDlW5XhNcJDQFWMSsJr3nMlDZbMlJQdwVUcRJ2l8T9N8h6nky6QsDVJvPv
xSxUQZazNHahFrdDTZGMHgke4EmoGXqCPC6JFf1zmnzz9/8q+6TN7D5/q/fpt/x3dbRjQ6jJSTI0
RdaNqOyMF6XYzQr/kpOPvvIvW/9mPPXQLC7eUW+l26XPlX0+y4c9Sf5/955BNUT1yQjEvE6q7dBG
GbZ25QuEdl40rFPlVbZPYTQgwDaDIfpm5gNCLe65aitpyik7oFdzJdwdXoNCQi7i3c8XQs01Ucac
LISaRJ/xg/CRnk+PtFb/XnosufP3/yr+Ilv9/we++Yc/nVD/0WhQujDS8RZvampPtngqJ7ZU63pv
PZRul/6fR0nfoiJ1rjzt/oGNYNV3YHe+qYLQf7jve9uiZmS1NDn3Ubpd5XEIrxMeAqwi5IDteVAv
J7z6qUR4DQi2PNbaoZbfXZTEkU0iGb3I2vdrp3oBnUpEvx63krlX3pR+TWn7UTb02TvJ/3JjQqWN
BuXNjCeT+uGX86ZGUvRto+iXkpWeZAecYKW51soyY6R+5lV/yVsaRHNFM1tFvpLLUjSR2pTPNjX3
Xe77ORFeMCwEWJUhvBZZOC0qcnMVyRAVStNYxpG4raW1GfNC8xhtzGOymOm/2ORf/+Dm9BqdmU+8
eULdWTyhhJlqxv8hNUK7D6xL6Um2JIY0KZ3FCZvAeyhl8SNIhV+ZmGYZ1zn0zeBVMj/TiMqeSNwx
pHXpHhwIlRd0QoBVACqvpZZuk+5r+s6fSz9Z0bnHnHHSlHsGXPwbPwwfZTy6LomSI6+6OfkbpdVX
U5t96u0Tav+rPpDc6pr5Fk0ltdrwKh7PxJkfaM/O8hOJ6CubdSBHu7LMLn83b9MqOT+J3RiaJc2H
pdtVHoVmQ+iAyXyrCJVX38pLDD4RSj+aMkopT/5Fmhpbx6KMWW/3A+/5QWDe5pP66u//ZfQOZvuQ
NMkS0gt9NaUn2ZLKa1GwqiyTtkp+ZnvGkcGjIysqnyOTVY3Sx4c1/8Fpktj53sy20u2K8IIeEGBV
0jHFzVAHfD9V7/Pq0r/y6mXxdsubGpXhLOXoWJQ1j0ZplpEfbgku09q/Po1Tqd7cw0q3+TLCK09a
ZZJWwtrzfi56OJ0mU3m5OSI3mfH8wzKp7JntS4GuoC7drggv6ANNiCNO7tVa/BaHOuARXkv03W5u
C7uaIJ9bhC1LVebuM9bauBlF+m7QdhYtN7zamG1Wq4VBNBs9180Auc9dVG6aSixvPiQ7eS0/gHXy
y7G7i6O9nYe5KNjA8NI9jj0YLZvuam/TMeSj8upV/ayu8prXszlWzrkyya5MJrV+4eUo0lni5pfc
+/I/uz2c2iODOEpvkaqMqX0SVooz3frvtbp/cpamcrvCcBXtBoaXvLYm6j/aBEYCAmxEFR36WZpc
YPLDyJZWAYM+C5oNlxqiL7F0m6+w8irIaMSklWRh3X94fdupz5Z70aZ5kxyXMhHZPrKT0xworV+V
5LM/j354MVmZ+zNV2QWyn/afXPo1gA2CABtxMtggv1AfDOHV2+Bmw8HbtXSbrzK8OioMlaVW5vO/
Uk72MzMztHjB0CqanNpnZNqu7FDrOfUtwVlJ5AZv6NLtusGV1/zFBZ94S91UDQJsxKkhrsYRXhUN
rzY5qSetxNa2+o+Ym43+YGZiIpt0TW/VJX1fRHvsa955aKcOvDfFUX7XdlXCy1XnFufHUYcAG1HF
jZ+W1NfZTSTfO6cQXhUOr44KTm66jpqp9UJzxVXvaz68caFKqzwicWqKXPXlBbXX12reg9I4s9Jc
OuhwG5XKSwpzWbxBW/66/Mfue5YOpILRgFGII8otASIdyVn6ubiljyhjtrHNuubvPm7h5aayd0ML
ZGmVJQ1ni5ZEceS9uQ6PXsErV+LF3/eYj3zp51rPARvdSiuEtWg2dBtz8QsrxUlm/a3h9iix1xLx
RbvLW45HksxiItNzXXl986KwFvx281icad1nDs6iCu21TToM2i9dP+uxf0r3acfrMDPLogdxKzly
TKefkx+Nt49FGD2owEaVUiwnguv2bv0hpek/B2O+nDvnpxla+/CSlGJZwyRTMl0Fc+qmrSC22vNl
UUrleTUdjNVM2P4j/y5/6ttqXuefseK/t9a84nc6/ynPI8+njKdYpiWXcevEafs15193Pgo7K5WS
/TXyfV4DTtRKK9M6FqX1rcGTLr+hNTmhVHbJlwbMuzSC5Ibs6XGyV15/9JTANzdmmVsNZ+BuG5Xw
chdeTFlY81Rm7T+/8dKtP3RTii1zLTk4flCBjbBd4/mp2xr+ozROn6S1kYUp3cJKfd/2EAsEusvM
djU1v9aVNsZISMmIR7d0WHuV5JQojVqHldHWJulslto7ZIpBSTsZa06kEmL7RVYLq+y6G5lkZLiS
75c+Tyv25fdlRLqWwlLp05VWW9naMKzXx+RNaI+0bt8BJY+VxTXTJMoflZNRmMqtWdanKarS4VVU
Ioq85mychWPh5GtuaP7T1Y9Wf3/Jtexfd6nqN6fwyJBv1cSMu6HOvu490QeCwD+leSwaWH2tJry6
2Hz5786/W+7FDltmYzTJ7CtM2R/JcxXHIIymsn0MG0yuAGcmVHbJB+YmtzygPjV3XytWcn9KrxDr
GV4uaqTCyS+DlQSFr41nJDRIQkPa++NW1FSW7mWmbxtPy4Jh309T+4+asu/6VN8f7KDsvv+8K7ru
0ofMrXaTXHItj93vIRQevru5Ndzqn5HFqbzHcz3PnJRl6Q6t9bk249M9L3ioljWRmUiCldvBlsQt
ScGOQHOh1vu7PAJD5effWJ/mx8VvnNmy2z9a39eajZ721ku3fHHyFvakX2y12369tMNLy3f1de+J
r6vV/YtdePVbvqcYAdpnm8z/vI+ubWaZtfGUdaugulUE3HrXSsmsJr2/F0u2uXXHR7LtpDA4cjCa
+qOX1hrT02wmJmS9chhVCLAKGGc2M0T2pR+Mrh07Kbx47mBLaiir3Bx97QO0I7xkIWMlv+EOY+35
YUCy+q/8ZhpLdRMdJq3v4iz7pjLevxrPu83T9KVZQz+57tfUwIBaPLDgwMyM2nXyeN/v0YF7ZnjX
+Hh+mprK/8iUSWWb/ZXTXNc2OduSvzWzqWdsdgGT/nmlaJcf+o/QJg9e+ZPFiZz0U6nQ3P2nRbhX
MLwKsn/9IJDLi4Ot2egpEmKjWolJs+Hu3aTkZC/hNbbVv3juSCQ3LPcdSbmayqs7vGT1N0OcpUf9
MNzmBwstB3GUyFWPrP3sJsAsJhDu/rKyNJRbUkpvPylURw5F1//RpeGl09OkEV6jDwFWBe3iSfrF
LvtgPElG/aEfel48J613WeZqrIXPoY0fai+QUosomnUnkq8w0z8T8b2U8edrO2q3/aBFB+VqefHH
dwE1RW4Bwl37SR3YTSx9GvPPvxb9ASxjQcit0lssdDg/E/s+946sjGDrtWvkPqmjafpU1vp8G6fn
aa0eqonPDMYCI02PSZSRzRI3btPNc9hj1vNC2Zd/3QZstA16ffmZtdYGYaiZ7MFsNnrK1fOVmPSF
lr2746NoIZBXm5TKa6t/8bEjUarb9y/2slbhJQt01+qhabXiz/gUPyvWtUd5zL9AzA8gpR9DZH++
viUwcpGTJO7CTb7H898r11KujAnrHqVxlmbWvuEPXxI03PRX8sbX4rsO66rsGIaRwWpykpSc2C+7
Ob5A18xrsyTd44fBdtMxFMf1WcXxnUqpL2hF/6g9/5N/9hvqm70+RrGAowzZ37WfuDFF0o8woFHn
OGJW424W85wEnLzPxaErn+FnPDrTRskvM9NTbcbnh2PBNvkUUm2mSZQvnZK3Mcr/FrJ4wMcp2wqD
HuvOfcVzD9ls2KnzuV2IBaFmzg7azL70TS8Ip6WYeOZf/7WR+8UGfIR1xmryFjJuuP/1fD8VpO/y
Q2+idSyWSrhv3/pahVe+XdkGoU+tyD6pcbGfX/p0uPr9/Ehrk6dYS49jovMD3z+1aImQx8tKAEkr
OaI9s4/j7I2vvTS4VarJRsNl22gcBzBQ2XEII6bzivfSaX6IZ+h8TpJzZOQDK50aoz4/d+TQF9/z
kpOPLrx1F36G9pC7v8xVVPklZgUPUlbj06RdxbZvaaX26hv51ExnF2nFj7PMF3mef6o0N7qm07Td
1KhI9xsIMsxWKTto1iq8HGkHZrbG87TnG8qS+O3/9J3g8s80VCp9NDLE+3iPkuvsG3rd9fFjTajf
GwTmjObRVuYmP+5jLcNLGv7CemiiuehLU5fWzpP3JC/rpn3aR9RodFepf/rue7ZZfdJ5Sca/qN3g
IiLj+V/PiL7why9Q/yn/jT6v6ik7FmEEubWjSvqSiuqq10l+c8kr03b/RlfT48tvvHe7TzvOU8zP
1kY9Jcvsg+tbA5NGREnsZpt3S5p0bo+ySC87YNY6vAoysEOCqr4l1Emc3Zpa+4qrnx/cKj+fnGRv
aoqkqXgdL0jaFw5SqTeUHZ/8RrD7Z868kpS+Su6xSKLj02y4UNGyDYJAx1n21MkX+Z/sFT7uOCHS
0gzeq7m8UDSb92u2htFVdjzCCJMD1PVVdUw26prZ5MbLdT2Zja7JyUlNNCWDCrizE37y//DYsdn4
dEN6r7X0K37NO0tGNUbNSE760hRn5pdtHlRBDLBe4eVytv26bG0W1msms2lKlt5lyHtD4/nqbvmx
XLTI2lsTa7j/ixBoNBZGQDbelzyNlHqzF5qzW8dcVWu16j/LxlpWXkKqr9qYVF/xvslLwgslgMoG
Bkm/1swM6c6JeWWGjf3tQB7dbzQMdcwBbDod/WidV+Av/ziH4cH4WYrM87QxF8kQ/aTJ0smfyf0D
vZoXy670jkd4FSQwlNK6NhZQHKd3K1bvNMrc0Nir7ix+RyqS/fvzsSBTU25Q+RDVGSsZuiorKMsA
nsYUZcWFkITj2a30iWzV5bLN5HXiljQZykCZPrcwrOVQ+e53nwWBUXErfuLkpfXPYsTgiavsuATY
HJjV5FTe1NhZTbz6r+LHsFW/riztDereKYkM/Igjud9KoswNIik7SI5neC1w90lYzwtMECqKo/go
kf4bUvQhQ96+xl51pHPH5dV671seBlUikzfyLuLk6ZypvZ7nnSMjW1vNlhvssxFzG0oFumV7zcwd
jd4/eUntBei3OrGVHZsAmxAruWrvHABx5c18SkbZrynmV4Vj3iOSyFUYcnuCVDuDByaIVY427PUc
ZQen/Lx9u5/Vxjdhzbj74tI4uVMZ9SnD6h+jJL010M27Gi/ceahsR0qVdUGNdh68Nz1HMz1eKftk
InV+bcw3aUIURy0ZnSeDRsww763fNim7KOh67o7tKp/VeB4p4v+kxDs/uYt+LM+FvqsTV9n3EGBT
a3fgz1dlV1zLO9T27OIs5V/3PO8x0rzYnHX9ZO7E3bkxNqbyyi05cOXsztKrR8rzazqQG3oVUetY
nDHRQU36AJGVBPoicXvar/bUXaTUwzyPHpalfIpS6iGe5++QG4JlOi+5GVhuEpcZXIqm1SWvvcha
93kVpO9rbCw0c7Otj069tP4bMnils5qGE0/ZdxHghCCd/O0lQOana3r1zclFhmkvk9orQ9hbc+6e
Mrd+15qdpMWi6q3soOz58+7nsG7iLWnok6nVtUeen/dUmR61pMSe3ATuZjZJLVmbuCmZ3H1zMvHl
kPfOzQfrWkwP1X9W+SyoeTaaS587eWk4gybEE1vZsQJwYsn7ykznsPTLb0yeZLS+QmvtBi8kUTvI
ljupcM/KqXvzlh2QZeG19Od5I2PHDBRLo8EN9XBhpXR+y3fPlxnqva1veLmblz3f19Zm9xzLoke9
8SVb75YZXdCMeGLCcioAnZSS+5xSGbUnfUJyhf+Wvf4/XP1c8+Q0S59ubfqvQS3UvsyOYa0sO9N1
yh50kl/a7Lfe4dWuF3OyLIj88Zb8YeXJpLtuUMZIh5f7PDqJkiwI/JPrKrhR9pPMw4gv8YkJOx6g
hLspvLiBd5rN6Ukmsxdf5fnm7DhiytJYAk/mze9rY8IrN/AgH2L5nYGPX7+h8oPfO5Osm+bNHole
2Xhp7e3oDzsxlX03AaCtcxqv8UkOTjstfp7S+vVh3XtwczaSfiPXP7Z4gyG8eus32rAw6OTkRiRq
bY2n6NhcdN4bLtv6VfSHnXgGfUcAoIfOILv83cce7IXBG7TWL5Tskpt729MGz98QPehEXXYALr/P
a8GmrLza5LPJDd1BGOg0tV8Pfe8xX6hRK5/nc5ibtmEzQB8YwDLls3rIHIzsveUlW+56017/RZza
p2Y221/fWjMyzZHvywzyvLAMjTgufV65zR5e7jMqraNWnNXr3jnNZnSN7BcZSbrM3QkVNvB7DgCD
FXPsybyLMsHtGWee9Wwi+m82s7uCwD8rarpJg83iSCk78FB59danOTYd2xJ4R440n9V42dg0mhJP
HGXHEQAMobNZUcjCm1Er+XO3OvEhuZmYZWoqd7yVHXQIr2WFl5up3/M8WaH8cBon57/u0tp3i7Xz
hth1UGFoQgRYA0Wzolz9y5/GhIqvfn5wSfNI/Ha/FhittV3SpNgDwmt54eUuCJRWaZKR75v7kdLX
tltqcW47AZRdDALACkjToszqLsF25Xuji/16cF0apWSzTNbt6tlPg/Bafni5AGs/jJnTLdtCGVo/
9UcvrTUmb2FPVoxewe6DikCAAayjS65l/7pLVXLFe5ovCmvB24n1tjiK3H1jnS+L8FpdeAkZWi+V
rvG0bTajxzcu2/Iv8ldKKTQlblIIMIB1VlQCr77+2PlhPfyAF5gzmrNR6gZ3FB1ji3WMWBx0kJ4I
ow3nDTGKsxhab9Psuy2eO+/Ajh2HMbR+80I7McA6k2YsCbE3X7zlC/cdPPaLcSudHtsWeu5+MWZZ
DbobwmvFN3/L0PokStKw7p/m2/pfuKH1+zC0frNCBQZwnHSOVHzt+9PfM4beYrTxoqa7+TkfpYjw
WnF4FdontbRWD7y5Y60Xve6l9fdiaP3mhAADOI7csi1EqqGUfc0N8QVBqP/MD8wFUdNSliapUu6e
sd7TwbdVr9nQrVNGzORSetDmXqtpt6Q/zPOMLCjT5FZyzpWX1b8ra7/Jdh/0+lAtaEIEOI5kmiM5
iUpFcPWLg1t/9NmvPa4VZb+rDd9d3xp6JOtG9mpWrGB4yf1ZsgilzNwvfzzPV4tn7++0VuElpJpN
05SMMVsyo2++9tov+btnSF4fF+2bCAIMYAPIzB2Tk6yvu+7RyZ/s9a5Jj0Y/H7fS9xqjYpmKKq9Y
pH+se7mWvjZ4VvkueXJlnl9T9S2hYZt9M42icZtlN23ZFiprZenMbmsZXgthr3XUjNKt24IL7rWP
ukq2OfrDNhdcjQBsKFbT0+SmopK3ceW7o7N9X19FSo17gTHRXEJs3b1j8zN5LLHB4dU+iXAeXER+
GBrPECVx+j0i+/ofH/3+Tde84szoNdccvv+2sfqtypjTkjjhYub+9Qivhb5EJq106vnGxK34KVe9
rP4p9IdtHggwgBHQOaeivJ3J90XnsNavIKLnBqEXJhFRmrQskZI2sIWFJzc4vGSFZIkuuTk7CALS
mihJsm/YLHvbUToy85aXnHzUfZ5pDmR2ksZfNJ8UjgV/H0epVJdGloHurt5KKrOyyk0sHgjDbI3v
KWZ7d6b8R131Irp3Eqs4bwoIMIARIs2K8nYajXywweR7W2cp33uWzfglnu+dKkMg4igjm0kAkAsz
5Qbu9R4cUXaAu58vCo1Oix/f7sOybrwkkwmCUBmfKG4mGZH+tFL8jmSr9wkJK3mevNohF7zF/XCT
1zantm2vTTaPRil13tC9huG15H1bm41trZnmXPKh114ajGOWjs2h7PsNABtAguzAblL5HItEf/pu
3jYXpheyVS9mthcGgb9NIitLpDJLpMjISBErJlkMS8vPVJ9QK5SGF8u4QcksF5Ty71obX/u+Jm2I
UreGJx+QnFKZmbnqxUr+3ekMrs7NVzTfvf766O9rY8GTmrNRprQy6xle89pTTR053Pqd111WfwdW
ca4+BBjACJMg272bVNFHJiZv5FPJ0vmcJb+qNF3ATGeENd9NTWWtBBoTZ6mblYIUuZWi29zxPn/Q
t/9e/pvzispx5ZwipbWvtdFkZGykJkpToiRKfqI1fc0o/Qnl2c+eHvpfKd7bQjNoXnH12qz5UHbi
11/bOs0L/S+w5R1pkmrp4ut6kwMMmnar58/a3NB646aamovS7Jeuujj8OobWV9ug/Q0Ao4JZTc+Q
3j9Obhh+8bakKSy4k87MVHY+Z/x4y3Qap3YXK75/WAu1BI/8kTRxY/+KPrPFzXXt33MhmBFlKVGW
JYfZ0l1K0Q+I1Oetos9S5n2tcbG6r3OzSFW1fz9x0exZpqjCJt81N7F9e/2v547FMuGuC+CyE9JK
w6t4bhkdWauHptWKvnb6zvDR8vfjWMW5ssq+LwAwYiYnJ/Xu3VPu2O2szApXXHvfjpo39pAgDE+J
WtE5xpidWWoNaTpfEfnSJCiB2P599jyt0tR+nxR9zze+DHO/zXLyk20PrB+4tUUHi2bM+dDM++n0
gd0zPDMx3rfaGqRovvvja1vvGdsSvnButpVpLQ2T/a02vAoya/3Y1tA7djR++1UvC1+JpsTqQoAB
VBorWbxRAmX3buLlVELDkmY2msqff62qFTcjyRSprQ+nehwnX/c8c1ocxVbmMuz1vtYqvDpkQRiY
1tHWk696OYbWVxUCDGCTKcJB+s727ydFe/IPeOCeGd61f7xn35T73ZPz88Hue4hnZCCGa1qTv+nd
n7VaxVInb3jnsV8wteCfbMZkrV1yv9s6hJcb/m+Mp8jauxMVnfval2y9WwJ12GZQGA1daxIBQPXJ
dFVdg+MbK/tM6311K+t0SfPdH16m/qXxF60/2LotfFtzdqE/zEVnr7feMfhkkMHvX+k0TrOxLeEp
3OQblVJPnp7Ob2GA6sAOA4AN02ioVEJs8qW1tzePxZ+qjQWetfkSM+sXXnlNqbUyrbk4rW0JLnrj
O1u/J/2JMsBkwzYGLBsCDAA2msydqJSK98ZRck8QeFqmzVjyptak8upuEGVi05pLsiAw/+NN74x+
TkJMmjY3eoPAcNa7lQAAoFQxtP6P39V65tiWYCZuJSm3h9Y76xBeBRlaH9YCE0fpV5uh/xj6HsVT
Dbk1bn36/mDt4EoDADZce3Z+749eVvtQcy5+59i2wJPh7usdXkLmcYxbcbplq/9z9Wb8GzKQY+oW
rOJcBajAAGAkFDN5/PuRe8cy2vE53/cfFTVb80PrB52syk5kpbWUq8JCWX7lM80fh0+SDYIRiaMP
FRgAjAQZPSkzjVzxkpOPchQ9j2121BgjN10PXIVyteHVfrxO4pS00b/gPbD5EAmvYmJlGF0IMAAY
GTJNlkyPddVvb/t61EyurI/5RuYs7vcG1yi83ArOzBn7gV/zfX+XvJ7cGzcyGwZ6QoABwEhpXKhS
CTGZMX5uNvlQfUvoyXIoi99kWbqUNRsueTyT9WTi4ozdHInFjd0wuhBgADB69sks+qzY8y+LouTH
XuBrmV6/eKNrHl4dmNgfvQ0CvSDAAGDkSB+UzL5/1YvVPVmS7TVGFm/Oa6r1DC/33IwZiqoCAQYA
I6kYWn/Vy+qfiprx2+tbAiOLUg56s8tuNuyqvEhJjceK/n0kNwgsUXYxAwCwYYqh9fIGvnMw+lJY
C3+2NddexXmR1YSXUCxLy3g2StLzrrws/Gox2fCGfXgohQoMAEZWMbReqjGj1W/ZLDtmfCnEuGtW
/VWHF5E1nqeSJP1Ryx76dnuD9Jy5H0YHAgwARpoMrZeppl59cfj1OE5eHgSeTLibV0aywnRJzJQ1
M7mfW7ZhqEmRnW78zimzMgqyPas/jDAEGACMPNcfdgt7r31p/b3NuWh6bGtorLXZUOE0gDyeLbPS
RkVRmlhfXe9+fU87IGGkIcAAoBr2kZsdw7fJy6O55J7A8zT3mrW+bahwy1dOS8e2eCaO0ze+5uLa
N6Xak6qvGhvlxIYAA4BKkKH1MjvG5ZdtuzuN7WV+4CktC6+wXdKIOGx4sbXplm2hf2w2+pd/9/b/
ySSzHh9H9VUVZfsZAGCkFEuv/Mm7mheP1WvXxVHM1rKVWeXljZad1PJ7vVztlo5tC/24lX7xiDr2
1KmX7DjoHt++3wxGHyowAKiUoj/sqpfVr59rti7xfU9mks/vEWNZzbl7hGIXF1xyL5lSW7e78Prc
kaPHntq4+KT7pqbyKRErtTFOcAgwAKgcN1/iJLsQa81lv2Sz7NYtW0NPgkwpo/Jpp1ygFX8yCS/P
hEp+z3gmnpuLG//2pdsubLzqpPukbw3Lp1RPWbUNADCyiubESy75kv+IR//sb5Km5zHzY4znbZGJ
eYVSRFKXxbGszJL9h1F6Ok3S919+WfgN+bncLI3Kq5oQYABQaYurp3e8hx/aJDorjaLzFSnf9xVb
q7/PbPdT/ScHLn/+Tx2TD5yHnwzYQLMhAABsGFYSSCVrXzrS9IjFKjcHVGAAsKlIOMlw+671vPYR
HdhNPCND5DFQAwAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAACru/wFTegx6ZaVj2AAAAABJRU5ErkJggg==
EOF

cat > $D/MarkView.java <<'EOF'
package org.searchit.mobile;

import android.content.Context;
import android.graphics.Canvas;
import android.graphics.LinearGradient;
import android.graphics.Paint;
import android.graphics.Path;
import android.graphics.Shader;
import android.view.View;

/** The open book with a magnifier: the Search IT mark. */
final class MarkView extends View {
    private final Paint paint = new Paint(Paint.ANTI_ALIAS_FLAG);
    private final Path page = new Path();

    MarkView(Context c) {
        super(c);
    }

    @Override
    protected void onDraw(Canvas canvas) {
        float w = getWidth();
        float h = getHeight();
        paint.setStyle(Paint.Style.STROKE);
        paint.setStrokeCap(Paint.Cap.ROUND);
        paint.setStrokeJoin(Paint.Join.ROUND);
        paint.setStrokeWidth(w * 0.065f);
        paint.setShader(new LinearGradient(0, 0, w, h, UI.ACCENT, UI.VIOLET, Shader.TileMode.CLAMP));
        for (int side = 0; side < 2; side++) {
            page.reset();
            page.moveTo(x(side, 0.5f, w), h * 0.26f);
            page.quadTo(x(side, 0.3f, w), h * 0.16f, x(side, 0.08f, w), h * 0.22f);
            page.lineTo(x(side, 0.08f, w), h * 0.68f);
            page.quadTo(x(side, 0.3f, w), h * 0.62f, x(side, 0.5f, w), h * 0.74f);
            page.close();
            canvas.drawPath(page, paint);
        }
        float cx = w * 0.66f;
        float cy = h * 0.62f;
        float r = w * 0.19f;
        paint.setShader(null);
        paint.setStyle(Paint.Style.FILL);
        paint.setColor(UI.BG);
        canvas.drawCircle(cx, cy, r, paint);
        paint.setStyle(Paint.Style.STROKE);
        paint.setShader(new LinearGradient(0, 0, w, h, UI.ACCENT, UI.VIOLET, Shader.TileMode.CLAMP));
        paint.setStrokeWidth(w * 0.075f);
        canvas.drawCircle(cx, cy, r, paint);
        canvas.drawLine(cx + r * 0.72f, cy + r * 0.72f, w * 0.9f, h * 0.9f, paint);
        paint.setShader(null);
        paint.setColor(0xFFFFFFFF);
    }

    private static float x(int side, float u, float w) {
        return side == 0 ? u * w : (1f - u) * w;
    }
}
EOF

cat > $D/IconView.java <<'EOF'
package org.searchit.mobile;

import android.content.Context;
import android.graphics.Canvas;
import android.graphics.LinearGradient;
import android.graphics.Paint;
import android.graphics.Path;
import android.graphics.RectF;
import android.graphics.Shader;
import android.view.View;

/** Small line icons drawn in code, so the app needs no image files. */
final class IconView extends View {
    private final Paint paint = new Paint(Paint.ANTI_ALIAS_FLAG);
    private final Path path = new Path();
    private final RectF box = new RectF();
    private String kind;

    IconView(Context c, String kind) {
        super(c);
        this.kind = kind;
    }

    void setKind(String k) {
        kind = k;
        invalidate();
    }

    @Override
    protected void onDraw(Canvas c) {
        float w = getWidth();
        float h = getHeight();
        paint.setStyle(Paint.Style.STROKE);
        paint.setStrokeCap(Paint.Cap.ROUND);
        paint.setStrokeJoin(Paint.Join.ROUND);
        paint.setStrokeWidth(w * 0.075f);
        paint.setColor(0xFFFFFFFF);
        paint.setShader(new LinearGradient(0, 0, w, h, UI.ACCENT, UI.VIOLET, Shader.TileMode.CLAMP));
        path.reset();
        if (kind.equals("code")) {
            path.moveTo(w * 0.38f, h * 0.28f);
            path.lineTo(w * 0.16f, h * 0.5f);
            path.lineTo(w * 0.38f, h * 0.72f);
            path.moveTo(w * 0.62f, h * 0.28f);
            path.lineTo(w * 0.84f, h * 0.5f);
            path.lineTo(w * 0.62f, h * 0.72f);
            path.moveTo(w * 0.56f, h * 0.22f);
            path.lineTo(w * 0.44f, h * 0.78f);
            c.drawPath(path, paint);
        } else if (kind.equals("network")) {
            c.drawCircle(w * 0.5f, h * 0.5f, w * 0.36f, paint);
            box.set(w * 0.34f, h * 0.14f, w * 0.66f, h * 0.86f);
            c.drawOval(box, paint);
            c.drawLine(w * 0.14f, h * 0.5f, w * 0.86f, h * 0.5f, paint);
            c.drawLine(w * 0.5f, h * 0.14f, w * 0.5f, h * 0.86f, paint);
        } else if (kind.equals("shield")) {
            path.moveTo(w * 0.5f, h * 0.1f);
            path.lineTo(w * 0.84f, h * 0.22f);
            path.lineTo(w * 0.84f, h * 0.5f);
            path.quadTo(w * 0.84f, h * 0.8f, w * 0.5f, h * 0.92f);
            path.quadTo(w * 0.16f, h * 0.8f, w * 0.16f, h * 0.5f);
            path.lineTo(w * 0.16f, h * 0.22f);
            path.close();
            path.moveTo(w * 0.35f, h * 0.5f);
            path.lineTo(w * 0.46f, h * 0.62f);
            path.lineTo(w * 0.66f, h * 0.38f);
            c.drawPath(path, paint);
        } else if (kind.equals("db")) {
            box.set(w * 0.2f, h * 0.12f, w * 0.8f, h * 0.34f);
            c.drawOval(box, paint);
            c.drawLine(w * 0.2f, h * 0.23f, w * 0.2f, h * 0.76f, paint);
            c.drawLine(w * 0.8f, h * 0.23f, w * 0.8f, h * 0.76f, paint);
            box.set(w * 0.2f, h * 0.36f, w * 0.8f, h * 0.58f);
            c.drawArc(box, 0, 180, false, paint);
            box.set(w * 0.2f, h * 0.65f, w * 0.8f, h * 0.87f);
            c.drawArc(box, 0, 180, false, paint);
        } else if (kind.equals("web")) {
            box.set(w * 0.12f, h * 0.2f, w * 0.88f, h * 0.8f);
            c.drawRoundRect(box, w * 0.08f, w * 0.08f, paint);
            c.drawLine(w * 0.12f, h * 0.38f, w * 0.88f, h * 0.38f, paint);
            c.drawPoint(w * 0.24f, h * 0.29f, paint);
            c.drawPoint(w * 0.36f, h * 0.29f, paint);
        } else {
            box.set(w * 0.1f, h * 0.28f, w * 0.9f, h * 0.72f);
            c.drawOval(box, paint);
            c.drawCircle(w * 0.5f, h * 0.5f, w * 0.1f, paint);
            if (kind.equals("eyeoff")) {
                c.drawLine(w * 0.2f, h * 0.84f, w * 0.8f, h * 0.16f, paint);
            }
        }
        paint.setShader(null);
    }
}
EOF

python3 - <<'PYEOF'
p = 'android/src/org/searchit/mobile/MainActivity.java'
s = open(p).read()

NEW_LOGIN = r'''    /** A password box with a show/hide eye on its right edge. */
    private FrameLayout passField(EditText e) {
        FrameLayout f = new FrameLayout(this);
        LinearLayout.LayoutParams flp = new LinearLayout.LayoutParams(-1, -2);
        flp.bottomMargin = UI.dp(this, 10);
        f.setLayoutParams(flp);
        e.setLayoutParams(new FrameLayout.LayoutParams(-1, -2));
        e.setPadding(UI.dp(this, 16), UI.dp(this, 12), UI.dp(this, 52), UI.dp(this, 12));
        f.addView(e);
        IconView eye = new IconView(this, "eye");
        FrameLayout.LayoutParams elp = new FrameLayout.LayoutParams(UI.dp(this, 26), UI.dp(this, 26));
        elp.gravity = Gravity.END | Gravity.CENTER_VERTICAL;
        elp.rightMargin = UI.dp(this, 14);
        boolean[] shown = {false};
        eye.setOnClickListener(v -> {
            shown[0] = !shown[0];
            int pos = Math.max(0, e.getSelectionStart());
            if (shown[0]) {
                e.setTransformationMethod(android.text.method.HideReturnsTransformationMethod.getInstance());
            } else {
                e.setTransformationMethod(android.text.method.PasswordTransformationMethod.getInstance());
            }
            e.setSelection(Math.min(pos, e.getText().length()));
            eye.setKind(shown[0] ? "eyeoff" : "eye");
        });
        f.addView(eye, elp);
        return f;
    }

    private void showLogin(boolean register) {
        screen = LOGIN;
        boolean wide = isWide();
        ScrollView sv = new ScrollView(this);
        sv.setFillViewport(true);
        sv.setVerticalScrollBarEnabled(false);
        LinearLayout root = new LinearLayout(this);
        root.setOrientation(wide ? LinearLayout.HORIZONTAL : LinearLayout.VERTICAL);
        root.setGravity(Gravity.CENTER);
        int pad = UI.dp(this, 20);
        root.setPadding(pad, pad, pad, pad);
        sv.addView(root);

        LinearLayout brand = vertical();
        brand.setGravity(Gravity.CENTER);
        int bs = UI.dp(this, wide ? 150 : 96);
        brand.addView(new MarkView(this), new LinearLayout.LayoutParams(bs, bs));
        LinearLayout lg = logo(wide ? 36f : 28f, false);
        lg.setPadding(0, UI.dp(this, 8), 0, 0);
        brand.addView(lg);
        TextView tag = UI.label(this, "Search. Learn. Discover.", 17, UI.MUTED, false);
        tag.setGravity(Gravity.CENTER);
        tag.setPadding(0, UI.dp(this, 6), 0, UI.dp(this, wide ? 0 : 20));
        brand.addView(tag);
        if (wide) {
            root.addView(brand, new LinearLayout.LayoutParams(0, -2, 1f));
        } else {
            root.addView(brand, new LinearLayout.LayoutParams(-1, -2));
        }

        LinearLayout card = vertical();
        card.setBackground(UI.glass(this, 22, UI.CARD, UI.EDGE));
        int p = UI.dp(this, 22);
        card.setPadding(p, p, p, p);
        if (wide) {
            root.addView(card, new LinearLayout.LayoutParams(UI.dp(this, 440), -2));
            root.addView(new View(this), new LinearLayout.LayoutParams(0, 1, 0.35f));
        } else {
            root.addView(card, new LinearLayout.LayoutParams(Math.min(UI.dp(this, 460),
                    getResources().getDisplayMetrics().widthPixels - 2 * pad), -2));
        }

        LinearLayout tabs = new LinearLayout(this);
        tabs.setOrientation(LinearLayout.HORIZONTAL);
        tabs.setBackground(UI.glass(this, 24, UI.CARD, UI.EDGE_SOFT));
        int tp = UI.dp(this, 4);
        tabs.setPadding(tp, tp, tp, tp);
        tabs.addView(navItem("Login", !register, () -> {
            if (register) {
                showLogin(false);
            }
        }));
        tabs.addView(navItem("Register", register, () -> {
            if (!register) {
                showLogin(true);
            }
        }));
        LinearLayout.LayoutParams tabsLp = new LinearLayout.LayoutParams(-1, -2);
        tabsLp.bottomMargin = UI.dp(this, 16);
        card.addView(tabs, tabsLp);

        TextView title = UI.label(this, register ? "Create your account" : "Welcome back", 20, UI.TEXT, true);
        title.setPadding(0, 0, 0, UI.dp(this, 14));
        card.addView(title);

        EditText user = field("Username", false);
        EditText pass = field("Password", true);
        EditText confirm = register ? field("Confirm password", true) : null;
        card.addView(user);
        card.addView(passField(pass));
        if (confirm != null) {
            card.addView(passField(confirm));
        }

        TextView error = UI.label(this, "", 15, UI.BAD, false);
        error.setPadding(UI.dp(this, 2), 0, 0, UI.dp(this, 8));
        card.addView(error);

        card.addView(button(register ? "Create account" : "Login", () -> {
            String u = user.getText().toString().trim();
            String pw = pass.getText().toString();
            String name = null;
            String err = null;
            if (u.isEmpty() || pw.isEmpty()) {
                err = "Enter your username and password.";
            } else if (register) {
                if (!pw.equals(confirm.getText().toString())) {
                    err = "Passwords do not match.";
                } else {
                    err = accounts.register(u, pw);
                    name = u;
                }
            } else {
                name = accounts.login(u, pw);
                if (name == null) {
                    err = "Wrong username or password.";
                }
            }
            if (err != null) {
                error.setText(err);
                return;
            }
            accounts.setCurrent(name);
            prog = new Progress(this, name);
            query = "";
            category = "All";
            showBrowse();
        }));

        putColumn(sv, 1100);
    }

    /** The Popular Topics row on the Home screen. Tapping a tile filters the list. */
    private View popularRow() {
        LinearLayout wrap = vertical();
        TextView head = UI.label(this, "Popular Topics", 17, UI.TEXT, true);
        head.setPadding(UI.dp(this, 2), UI.dp(this, 16), 0, UI.dp(this, 8));
        wrap.addView(head);
        HorizontalScrollView hs = new HorizontalScrollView(this);
        hs.setHorizontalScrollBarEnabled(false);
        LinearLayout row = new LinearLayout(this);
        row.setOrientation(LinearLayout.HORIZONTAL);
        hs.addView(row);
        String[] names = {"Programming", "Networking", "Cybersecurity", "Database Management", "Web Development"};
        String[] shortNames = {"Programming", "Networking", "Cybersecurity", "Databases", "Web Dev"};
        String[] kinds = {"code", "network", "shield", "db", "web"};
        for (int i = 0; i < names.length; i++) {
            String full = names[i];
            boolean on = category.equals(full);
            LinearLayout t = vertical();
            t.setGravity(Gravity.CENTER_HORIZONTAL);
            t.setBackground(UI.glass(this, 16, UI.CARD, on ? UI.ACCENT : UI.EDGE_SOFT));
            t.setPadding(UI.dp(this, 8), UI.dp(this, 12), UI.dp(this, 8), UI.dp(this, 10));
            int is = UI.dp(this, 34);
            t.addView(new IconView(this, kinds[i]), new LinearLayout.LayoutParams(is, is));
            TextView l = UI.label(this, shortNames[i], 13, UI.TEXT, false);
            l.setTypeface(Fonts.bold());
            l.setSingleLine(true);
            l.setPadding(0, UI.dp(this, 6), 0, 0);
            t.addView(l);
            t.setOnClickListener(v -> {
                category = on ? "All" : full;
                showBrowse();
            });
            LinearLayout.LayoutParams tlp = new LinearLayout.LayoutParams(UI.dp(this, 104), -2);
            tlp.rightMargin = UI.dp(this, 10);
            row.addView(t, tlp);
        }
        wrap.addView(hs);
        return wrap;
    }

'''

# 1. drop a duplicate logo(float,boolean) if present (earlier stage 6 ran twice)
sig = '    private LinearLayout logo(float sp, boolean mark) {'
first = s.find(sig)
second = s.find(sig, first + 1)
if second != -1:
    end = s.index('    private TextView heading(String text) {')
    s = s[:second] + s[end:]
    print('removed duplicate logo')

# 2. new login screen
if 'passField(' not in s:
    a = s.index('    private void showLogin(boolean register) {')
    b = s.index('    // ------------------------------------------------------------------- Nav')
    s = s[:a] + NEW_LOGIN + s[b:]
    print('login replaced')

# 3. Home header + Popular Topics
old_head = '''        col.addView(logo(26f, true));
        TextView sub = UI.label(this, "IT learning and resource discovery", 15, UI.MUTED, false);
        sub.setPadding(0, UI.dp(this, 4), 0, UI.dp(this, 14));
        col.addView(sub);
'''
new_head = '''        col.addView(UI.label(this, "Welcome to", 16, UI.MUTED, false));
        col.addView(logo(28f, true));
        TextView sub = UI.label(this, "Explore the world of IT", 15, UI.MUTED, false);
        sub.setPadding(0, UI.dp(this, 4), 0, UI.dp(this, 14));
        col.addView(sub);
'''
if old_head in s:
    s = s.replace(old_head, new_head)
    print('home header replaced')
old_box = '        col.addView(box, new LinearLayout.LayoutParams(-1, -2));\n'
if 'col.addView(popularRow())' not in s and old_box in s:
    s = s.replace(old_box, old_box + '        col.addView(popularRow());\n', 1)
    print('popular row added')

open(p, 'w').write(s)
PYEOF

echo "Stage 7A applied. Now run: bash android/build.sh"
