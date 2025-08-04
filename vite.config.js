import glsl from 'vite-plugin-glsl'
export default {
    base: '/threejs-glsl-no3-2/',  
    build: {
      outDir: 'docs',
    },
    plugins: [glsl()]
}
