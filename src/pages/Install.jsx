import React,{useState} from 'react'
import {Page} from '../components.jsx'

const commands={
  macOS:'curl -fL https://github.com/EMN90909/Noqeri/releases/download/v0.1.5.2/noqeri-sdk-0.1.5.2-macos-aarch64.tar.gz -o noqeri-sdk.tar.gz\ntar -xzf noqeri-sdk.tar.gz\n./noqeri-sdk/bin/noqeri --version\n./noqeri-sdk/bin/noqeri pkg --help',
  Linux:'curl -fL https://github.com/EMN90909/Noqeri/releases/download/v0.1.5.2/noqeri-sdk-0.1.5.2-linux-x86_64.tar.gz -o noqeri-sdk.tar.gz\ntar -xzf noqeri-sdk.tar.gz\n./noqeri-sdk/bin/noqeri --version\n./noqeri-sdk/bin/noqeri pkg --help',
  Windows:'Invoke-WebRequest https://github.com/EMN90909/Noqeri/releases/download/v0.1.5.2/noqeri-sdk-0.1.5.2-windows-x86_64.zip -OutFile noqeri-sdk.zip\nExpand-Archive noqeri-sdk.zip -DestinationPath .\n.\\noqeri-sdk\\bin\\noqeri.exe --version\n.\\noqeri-sdk\\bin\\noqeri.exe pkg --help',
  Manual:'The v0.1.5.2 SDK contains the compiler, runtime, standard library, Nodules package manager and build tools. If a host asset is unavailable, build from the official Noqeri source and run the release qualification gates.'
}
const steps=[
  ['Download the SDK','Each official host archive contains the Noqeri compiler, NQRI runtime, standard library, Nodules package manager and build tools.'],
  ['Verify the toolchain','Run `noqeri --version`, then inspect the bundled release manifest and SHA-256 checksums.'],
  ['Create or build','Use `noqeri new`, `noqeri check`, `noqeri build-exe` and `noqeri pkg` without Node.js or an external runtime.'],
  ['Publish a Nodule','Set `NOQERI_NODULES_URL` and `NOQERI_REGISTRY_TOKEN`, then run `noqeri pkg pack` and `noqeri pkg publish`.']
]

export function Install(){
  const[os,setOs]=useState('Linux'),[open,setOpen]=useState(0),[copied,setCopied]=useState(false)
  async function copy(){await navigator.clipboard?.writeText(commands[os]);setCopied(true);setTimeout(()=>setCopied(false),1300)}
  return <Page kicker="INSTALL / SDK 0.1.5.2" title="Download the complete Noqeri toolchain." intro="Every official SDK archive bundles the compiler, runtime, standard library, Nodules package manager and build tools so a new installation can compile and package Noqeri projects immediately.">
    <div className="os-selector">{Object.keys(commands).map(x=><button key={x} className={os===x?'active':''} onClick={()=>setOs(x)}>{x}</button>)}</div>
    <section className="install-command"><header><span>INSTALL / {os.toUpperCase()}</span><button onClick={copy}>{copied?'Copied to clipboard ✓':'Copy command'}</button></header><pre><code>{commands[os]}</code></pre></section>
    <div className="install-helper">The SDK is a complete local toolchain: compiler, runtime, standard library, build tools and Nodules package manager.</div>
    <section className="install-stepper">{steps.map((s,i)=><article key={s[0]} className={open===i?'open':''}><button onClick={()=>setOpen(i)}><b>{i+1}</b><span>{s[0]}</span><em>+</em></button>{open===i&&<p>{s[1]}</p>}</article>)}</section>
    <section className="notice" aria-label="NoeSQL npm release status"><h3>NoeSQL 0.7.6 / npm package</h3><p>The NoeSQL npm publication is not yet verified as public. The expected command after signed publication is <code>npm install noesql@0.7.6</code>.</p></section>
  </Page>
}
