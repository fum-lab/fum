package org.fum.fuma;

public final class NativeBridge {
    private NativeBridge() {}

    public static native byte[] execute(byte[] input);
}
