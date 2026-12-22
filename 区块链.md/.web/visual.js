import {mountScene} from './scene.js'
try {
  mountScene(document.querySelector('#model'))
} catch {
  document.querySelector('#model')?.classList.remove('is-ready')
}
