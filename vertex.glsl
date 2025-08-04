varying vec3 vNormal;
varying vec3 vPosition;

void main(){
    // Position
 vec4 modelPosition = modelMatrix * vec4(position, 1.0);
 gl_Position = projectionMatrix * viewMatrix * modelPosition;
  
  /*
  法線ベクトルの変換
  modelMatrix * vec4(normal, 0.0)で
  法線ベクトルにモデルの変換（回転、スケール）を適用
  w成分が0で平行移動は適用されません
  modelNormal.xyzで変換された法線ベクトルを3次元ベクトルとしてvNormalに割り当て
  */
    vec4 modelNormal = modelMatrix * vec4(normal, 0.0);
    vNormal = modelNormal.xyz;
  
  /*
  モデルのワールド空間の位置
  */
    vPosition = modelPosition.xyz;
}