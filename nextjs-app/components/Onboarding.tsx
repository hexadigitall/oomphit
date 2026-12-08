'use client'
import { useState } from 'react'
export default function Onboarding({onComplete}:{onComplete:(data:any)=>void}){
  const [step,setStep]=useState(1)
  const [data,setData]=useState({goal:'',level:'',location:'',equipment:[] as string[]})
  const equipmentList=['Barbell','Bench','Dumbbells','Resistance Bands','Pull-up Bar','Treadmill','Kettlebell','Cable Machine','Floor Mat','None']
  return (
    <div className="fixed inset-0 z-50 bg-white p-6">
      <div className="max-w-lg mx-auto">
        <div className="flex gap-2 mb-8">{[1,2,3,4,5].map(s=><div key={s} className={`h-2 flex-1 rounded-full ${step>=s?'bg-[#FF4D00]':'bg-zinc-200'}`} />)}</div>
        {step===1 && <><h1 className="text-4xl font-black">Oomph-it!</h1><p>Move Sweat Thrive</p><button onClick={()=>setStep(2)} className="mt-6 bg-black text-white rounded-full px-8 py-3">Start - 60 sec personalization</button></>}
        {step===2 && <><h2>Goal Selection</h2><div className="grid grid-cols-2 gap-3 mt-4">{['Lose Weight','Build Muscle','Get Stronger','Improve Mobility','Endurance'].map(g=><button key={g} onClick={()=>{setData({...data,goal:g});setStep(3)}} className="border rounded-xl p-4">{g}</button>)}</div></>}
        {step===3 && <><h2>Experience Level</h2>{['Beginner','Intermediate','Advanced'].map(l=><button key={l} onClick={()=>{setData({...data,level:l});setStep(4)}} className="block w-full border rounded-xl p-4 mt-2">{l}</button>)}</>}
        {step===4 && <><h2>Where are you working out?</h2><div className="flex gap-2 my-3">{['Gym','Home','Travel'].map(loc=><button key={loc} onClick={()=>setData({...data,location:loc})} className={`px-4 py-2 rounded-full border ${data.location===loc?'bg-black text-white':''}`}>{loc}</button>)}</div><h3>What do you have access to?</h3><div className="grid grid-cols-2 gap-2 mt-3">{equipmentList.map(eq=><label key={eq} className="flex gap-2 border rounded-full px-3 py-2"><input type="checkbox" checked={data.equipment.includes(eq)} onChange={e=>setData({...data,equipment:e.target.checked?[...data.equipment,eq]:data.equipment.filter(x=>x!==eq)})} />{eq}</label>)}</div><button onClick={()=>setStep(5)} className="mt-6 bg-[#FF4D00] text-white rounded-full px-8 py-3">Generate Dashboard</button></>}
        {step===5 && <><h2>We found 12 Ready to Start routines for you!</h2><p>Based on: {data.equipment.join(', ')} | {data.goal} | {data.level} | {data.location}</p><button onClick={()=>onComplete(data)} className="mt-6 bg-black text-white rounded-full px-8 py-3">Go to Dashboard</button></>}
      </div>
    </div>
  )
}