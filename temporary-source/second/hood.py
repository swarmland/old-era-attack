def cowl(x,y,z):
    # Open horseshoe sections wrap the head. The front edge projects
    # over the brow, returning to the collar on each side of the jaw.
    profile=[
        (1.126,.46,.368,.035,.40),(1.173,.448,.39,.025,.47),
        (1.234,.393,.353,.028,.61),(1.327,.331,.347,.015,.73),
        (1.411,.323,.346,.002,.83),(1.521,.318,.361,.018,.86),
        (1.604,.307,.371,.03,.72),(1.66,.293,.387,.045,.51),
        (1.702,.268,.391,.058,.21),(1.731,.247,.37,.053,0),
        (1.776,.201,.295,.018,0),(1.819,.128,.194,-.03,0),
        (1.843,.042,.077,-.066,0),(1.85,.002,.002,-.085,0)]
    n=40
    for j,(h,r,d,offset,gap) in enumerate(profile):
        for i in range(n+1):
            a=gap+(tau-2*gap)*i/n
            creases=.025*sin(a*7+h*9)+.014*cos(a*11-h*4)
            fade=1.-max(0.,(h-1.38)/.47)
            radius=r+creases*fade
            depth=d+(.018*sin(a*9+h*14)-.066*cos(a))*fade
            lip=(.03 if i in (1,n-1) and gap else 0)
            v.append(tuple(round(q,4) for q in (x+(radius+lip)*sin(a),y+h+.018*fade*sin(3*a),z+offset+(depth+lip)*cos(a))))
            if i and j:
                q=len(v)-1
                c='30404a'
                if gap or j==9:
                    if i in (1,n): c=brass
                    if i in (2,n-1): c=navy
                face(c,[q-n-2,q-1,q,q-n-1])
    # Bias-cut, overlapping wool wraps. Lower the front between the clasps.
    for layer in range(3):
        n=52
        for j in range(6):
            t=j/5
            for i in range(n):
                a=tau*i/n
                h=1.013+layer*.081+.137*t-.136*max(0,cos(a))+.049*sin(a+layer*1.9)+.02*sin(a*3)
                w=.522-.056*layer-.059*t+.039*sin(t*pi)+.013*sin(a*9+layer)
                v.append((round(x+sin(a)*w,4),round(y+h,4),round(z+cos(a)*w*.834,4)))
            if j:
                for i in range(n):
                    q=len(v)-n+i
                    k=len(v)-n+(i+1)%n
                    face(brass if j==1 and layer==0 else ['30404a','474441','393c3d'][layer],[q-n,k-n,k,q])
    for s in [-1,1]:
        orb(brass,s*.374,1.106,.245,.054,.061,.032)
        orb('25474c',s*.374,1.106,.267,.037,.043,.026)
