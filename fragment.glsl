uniform vec3 uColor;
varying vec3 vNormal;
varying vec3 vPosition;

//アンビエントライト
vec3 ambientLight(vec3 lightColor, float lightIntensity){
    return lightColor * lightIntensity;
}

//ディレクショナルライト
vec3 directionalLight(vec3 lightColor, float lightIntensity, vec3 normal, vec3 lightPosition, vec3 viewDirection, float specularPower){ 
    vec3 lightDirection = normalize(lightPosition); 
    vec3 lightReflection = reflect(- lightDirection, normal);
  /*
  法線（面の向き）と光の方向のドット積
  同じ方向を指している場合に1
  90度の角度で交差している場合に0
  ベクトルが反対方向を向いている場合にマイナスの値の場合ありなので
　　 最大値を0.0にmax(0.0, shading)
  */
    float shading = dot(normal, lightDirection);
    shading = max(0.0, shading);
  
    // Specular
    float specular = - dot(lightReflection, viewDirection);
    specular = max(0.0, specular); //powを適用する前に、値を最大値0.0にクランプする
    specular = pow(specular, specularPower);//specularPower乗して。ピンポイントの効果
  
   // return lightColor * lightIntensity * shading;
   // return vec3(specular);
    return lightColor * lightIntensity * (shading + specular);
}

//ポイントライト
vec3 pointLight(vec3 lightColor, float lightIntensity, vec3 normal, vec3 lightPosition, vec3 viewDirection, float specularPower, vec3 position, float lightDecay){ 
    vec3 lightDelta = lightPosition - position;////フラグメントの位置から光源へのベクトルを基に計算
    vec3 lightDirection = normalize(lightDelta);
    vec3 lightReflection = reflect(- lightDirection, normal);
  
    float shading = dot(normal, lightDirection);
    shading = max(0.0, shading);
  /*
    lightDistanceは光源からフラグメントまでの距離
    距離が0のときdecay = 1.0
    距離が1単位増加すると光の強度は0になり距離がわずかに増加するだけで光が完全に消えてしまう
    距離に乗じる係数lightDecayを導入して減衰率を調整
*/ 
    float lightDistance = length(lightDelta);
    float decay = 1.0 - lightDistance * lightDecay;
    decay = max(0.0, decay);
  
    // Specular
    float specular = - dot(lightReflection, viewDirection);
    specular = max(0.0, specular); //pow を適用する前に、値を最大値で 0.0 にクランプする
    specular = pow(specular, specularPower);//specularPower乗して。ピンポイントの鋭い効果
  
    return lightColor * lightIntensity * decay * (shading + specular);
   // return vec3(decay);
}

void main(){
  vec3 color = uColor;
  //光情報を格納するための変数light(すべての成分が0のベクトルで初期化)
  vec3 light = vec3(0.0);
  
  vec3 normal = normalize(vNormal); 
  //視野ベクトル
  vec3 viewDirection = normalize(vPosition - cameraPosition);
  
  //アンビエントライトの効果(色と強度)をlightに加算
   light += ambientLight(vec3(1.0), 0.2);
  
  //ディレクショナルライト
   light += directionalLight(
        vec3(0.1, 0.1, 1.0), // Light color
        2.0,                  // Light intensity
        normal,              // Normal
        vec3(0, 0.0, 3.0),// Light position
        viewDirection,
        10.0
    );
  
  //ポイントライト
   light += pointLight(
        vec3(1.0, 0.1, 0.1), 
        2.0,                 
        normal,              
        vec3(0.0, 2.5, 0.0),
        viewDirection,
        10.0,
        vPosition,// Position
        0.4
    );
  
  
  //物体の色とライト（光）の色を掛け合わせることで、最終的な色を決定
    color *= light;

    // Final color
    gl_FragColor = vec4(color, 1.0);
    #include <tonemapping_fragment>
    #include <colorspace_fragment>
}