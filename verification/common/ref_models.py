"""Golden reference models for FPGA firmware verification."""

import numpy as np


def ml_decoder_ref(
    syndrome_bits,
    h_weights,
    h_biases,
    o_weights,
    o_biases,
    n_stab=64,
    hidden_units=64,
    corr_width=64,
    weight_w=8,
    bias_w=16,
    accum_w=32,
):
    """Golden model matching ml_decoder.sv quantized MLP inference.

    Args:
        syndrome_bits: int or list of 0/1, length n_stab
        h_weights: list[list[int]], shape [hidden_units][n_stab], weight_w-bit signed
        h_biases: list[int], length hidden_units, bias_w-bit signed
        o_weights: list[list[int]], shape [corr_width][hidden_units], weight_w-bit signed
        o_biases: list[int], length corr_width, bias_w-bit signed

    Returns:
        (argmax_idx, confidence, correction_bits) tuple
    """
    if isinstance(syndrome_bits, int):
        syndrome = [(syndrome_bits >> i) & 1 for i in range(n_stab)]
    else:
        syndrome = list(syndrome_bits)

    # Hidden layer: acc = bias + sum(weight[k][i] * syndrome[i]) for synd == 1
    hidden_act = []
    for k in range(hidden_units):
        acc = _sign_extend(h_biases[k], bias_w) if k < len(h_biases) else 0
        for i in range(n_stab):
            if i < len(syndrome) and syndrome[i]:
                w = (
                    _sign_extend(h_weights[k][i], weight_w)
                    if k < len(h_weights) and i < len(h_weights[k])
                    else 0
                )
                acc += w
        # ReLU: clamp to 16-bit unsigned
        hidden_act.append(max(0, min(acc, (1 << 15) - 1)) if acc >= 0 else 0)

    # Output layer: logits[n] = o_bias[n] + sum(o_weight[n][k] * hidden_act[k])
    logits = []
    for n in range(corr_width):
        acc = _sign_extend(o_biases[n], bias_w) if n < len(o_biases) else 0
        for k in range(hidden_units):
            w = (
                _sign_extend(o_weights[n][k], weight_w)
                if n < len(o_weights) and k < len(o_weights[n])
                else 0
            )
            acc += w * hidden_act[k]
        logits.append(acc)

    # Argmax
    argmax_idx = int(np.argmax(logits))
    confidence = max(min(logits[argmax_idx], 32767), -32768)
    correction = 1 << argmax_idx if argmax_idx < corr_width else 0

    return argmax_idx, confidence, correction


def cic_droop_ref(iq_samples, coeff0, coeff1, coeff2, n_stab=48, iq_width=12):
    """Golden model for cic_droop_compensation.sv 5-tap symmetric FIR.

    Args:
        iq_samples: list of I/Q sample vectors, each is list of n_stab*2 integers
        coeff0, coeff1, coeff2: Q1.15 coefficients (signed 16-bit)
        n_stab: number of stabilizers
        iq_width: bit width of I/Q samples

    Returns:
        list of filtered I/Q sample vectors (same format as input)
    """
    c0 = _q1_15_to_float(coeff0)
    c1 = _q1_15_to_float(coeff1)
    c2 = _q1_15_to_float(coeff2)

    delay_lines = [[0] * (n_stab * 2) for _ in range(5)]
    outputs = []

    for idx, sample in enumerate(iq_samples):
        # Shift delay lines
        for d in range(4, 0, -1):
            delay_lines[d] = delay_lines[d - 1][:]
        delay_lines[0] = list(sample)

        if idx < 4:
            outputs.append([0] * (n_stab * 2))
            continue

        result = [0] * (n_stab * 2)
        for s in range(n_stab):
            i0 = delay_lines[0][s * 2]
            q0 = delay_lines[0][s * 2 + 1]
            i1 = delay_lines[1][s * 2]
            q1 = delay_lines[1][s * 2 + 1]
            i2 = delay_lines[2][s * 2]
            q2 = delay_lines[2][s * 2 + 1]
            i3 = delay_lines[3][s * 2]
            q3 = delay_lines[3][s * 2 + 1]
            i4 = delay_lines[4][s * 2]
            q4 = delay_lines[4][s * 2 + 1]

            i_out = c0 * i2 + c1 * (i1 + i3) + c2 * (i0 + i4)
            q_out = c0 * q2 + c1 * (q1 + q3) + c2 * (q0 + q4)

            result[s * 2] = int(
                np.clip(round(i_out), -(1 << (iq_width - 1)), (1 << (iq_width - 1)) - 1)
            )
            result[s * 2 + 1] = int(
                np.clip(round(q_out), -(1 << (iq_width - 1)), (1 << (iq_width - 1)) - 1)
            )

        outputs.append(result)

    return outputs


def gray_to_bin(gray, width):
    """Convert gray code to binary."""
    binary = 0
    for i in range(width):
        bit = (gray >> i) & 1
        if i == 0:
            binary |= bit
        else:
            binary |= (bit ^ ((binary >> (i - 1)) & 1)) << i
    return binary


def bin_to_gray(binary, width):
    """Convert binary to gray code."""
    return binary ^ (binary >> 1) & ((1 << width) - 1)


def _sign_extend(value, width):
    """Sign-extend a width-bit integer."""
    if value & (1 << (width - 1)):
        return value - (1 << width)
    return value


def _q1_15_to_float(val):
    """Convert Q1.15 fixed-point to float."""
    if val & 0x8000:
        return (val - 0x10000) / 32768.0
    return val / 32768.0
