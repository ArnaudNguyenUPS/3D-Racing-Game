#ifdef GL_ES
precision mediump float;
precision mediump int;
#endif

uniform sampler2D texture;
uniform float modeNuit;
uniform float fogNear;
uniform float fogFar;
uniform float fogAmount;

varying vec4 vertColor;
varying vec4 vertTexCoord;

void main() {
  vec4 texColor = texture2D(texture, vertTexCoord.st);
  vec4 baseColor = texColor;

  if (baseColor.a <= 0.01 || (baseColor.r + baseColor.g + baseColor.b) < 0.01) {
    baseColor = vertColor;
  } else {
    baseColor = texColor * vertColor;
  }

  float depth = gl_FragCoord.z / gl_FragCoord.w;

  float fogFactor = smoothstep(fogNear, fogFar, depth);
  fogFactor = pow(fogFactor, 0.9);
  fogFactor = clamp(fogFactor * fogAmount, 0.0, 1.0);

  vec3 fogColorJour = vec3(0.82, 0.84, 0.88);
  vec3 fogColorNuit = vec3(0.08, 0.10, 0.14);
  vec3 fogColor = mix(fogColorJour, fogColorNuit, modeNuit);

  vec3 finalRgb = mix(baseColor.rgb, fogColor, fogFactor);
  gl_FragColor = vec4(finalRgb, baseColor.a);
}