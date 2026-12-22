import './globals.css';
import type { ReactNode } from 'react';
export const metadata={title:'SantaCircle | A little mystery. A lot of joy.',description:'Organize a thoughtful Secret Santa exchange.'};
export default function Layout({children}:{children:ReactNode}){return <html lang="en"><body>{children}</body></html>}
