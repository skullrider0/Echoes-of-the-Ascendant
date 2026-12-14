#include "../Source/Vale/Nightwing.h"
#include <cassert>
#include <cstdio>
int main(){
    Nightwing::Mesh m;
    int total=0,offset=1;
    for(auto& group:m.parts) for(auto& p:group){
        std::printf("usemtl %06x\n",Nightwing::Palette[&p-group]);
        for(auto v:p.vertices){
            assert(std::isfinite(v.p.Length()) && std::abs(v.n.Length()-1)<.00001);
            std::printf("v %.6f %.6f %.6f\n",v.p.x,v.p.y,v.p.z);
        }
        assert(p.indices.size()%3==0);
        for(int i:p.indices) assert(i>=0 && i<int(p.vertices.size()));
        for(size_t i=0;i<p.indices.size();i+=3){
            auto a=p.vertices[p.indices[i]].p,b=p.vertices[p.indices[i+1]].p,c=p.vertices[p.indices[i+2]].p;
            assert((b-a).Cross(c-a).Length()>1e-7);
            std::printf("f %d %d %d\n",offset+p.indices[i],offset+p.indices[i+1],offset+p.indices[i+2]);
            total++;
        }
        offset+=int(p.vertices.size());
    }
    std::fprintf(stderr,"%d triangles\n",total);
}
