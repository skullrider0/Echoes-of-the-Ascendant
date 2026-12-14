#pragma once
#include <cmath>
#include <vector>

// Centimetres. Forward X, lateral Y, up Z. Each group has its own joint.
namespace Nightwing
{
struct Point
{
    double x,y,z;
    Point operator+(Point b) const {return {x+b.x,y+b.y,z+b.z};}
    Point operator-(Point b) const {return {x-b.x,y-b.y,z-b.z};}
    Point operator*(double s) const {return {x*s,y*s,z*s};}
    Point Cross(Point b) const {return {y*b.z-z*b.y,z*b.x-x*b.z,x*b.y-y*b.x};}
    double Length() const {return std::sqrt(x*x+y*y+z*z);}
    Point Unit() const {return *this*(1./Length());}
};
enum Paint { Fur, Velvet, Plum, Rose, Amber, Ink, Pearl, Brass, PaintCount };
inline constexpr unsigned Palette[]={0x282039,0x4d365d,0x842050,0xe35474,0xff982c,0x100e22,0xffefd7,0xd49950};
struct Vertex {Point p,n;};
struct Surface {std::vector<Vertex> vertices; std::vector<int> indices;};
struct Mesh
{
    Surface parts[3][PaintCount];
    int joint=0;
    static constexpr double Tau=6.283185307179586;

    // Ellipsoid or tapered spine aligned between two endpoints.
    void Shape(Paint color,Point start,Point end,double w,double depth,double taper=0.)
    {
        auto& out=parts[joint][color];
        Point axis=end-start;
        Point u=axis.Unit().Cross(std::abs(axis.Unit().z)>.98?Point{1,0,0}:Point{0,0,1}).Unit();
        Point v=axis.Unit().Cross(u);
        int base=int(out.vertices.size());
        constexpr int N=24, H=14;
        for(int i=0;i<=H;i++){
            double theta=Tau*.5*i/H;
            double z=-std::cos(theta), r=std::sin(theta)*(1-taper*z);
            double dr=std::cos(theta)*(1-taper*z)-taper*std::sin(theta)*std::sin(theta);
            for(int j=0;j<N;j++){
                double a=Tau*j/N,c=std::cos(a),s=std::sin(a);
                Point p=start+axis*((1+z)*.5)+(u*(w*c)+v*(depth*s))*r;
                Point n=((u*(c/w)+v*(s/depth))*std::sin(theta)-axis.Unit()*(2*dr/axis.Length())).Unit();
                out.vertices.push_back({p,n});
                if(i==H) continue;
                int k=base+i*N+j,l=base+i*N+(j+1)%N;
                if(i) out.indices.insert(out.indices.end(),{k,l,k+N});
                if(i+1<H) out.indices.insert(out.indices.end(),{l,l+N,k+N});
            }
        }
    }

    void Wing(int side)
    {
        joint=side<0?1:2;
        double s=side;
        Point wrist{11,62*s,49}, elbow{-9,35*s,21};
        Shape(Fur,{0,0,0},elbow,7,6);
        Shape(Velvet,elbow,wrist,5,5);
        Shape(Pearl,wrist,{21,67*s,64},3,3,.85);
        Point tips[]={{-9,6*s,-16},{-16,43*s,-27},{-18,86*s,-20},{-15,126*s,2},{-5,153*s,36}};
        for(auto tip:tips) Shape(Fur,wrist,tip,2.4,2.7,.65);
        for(int panel=0;panel<4;panel++){
            auto& out=parts[joint][panel%2?Plum:Rose];
            int base=int(out.vertices.size());
            constexpr int N=18;
            for(int i=0;i<=N;i++) for(int j=0;j<=N;j++){
                double t=double(i)/N,b=double(j)/N;
                Point delta=tips[panel+1]-tips[panel];
                Point rim=tips[panel]+delta*b+Point{0,0,15*std::sin(b*Tau*.5)};
                Point p=wrist+(rim-wrist)*t+Point{-7*std::sin(b*Tau*.5)*std::sin(t*Tau*.5),0,0};
                Point dt=rim-wrist+Point{-7*std::sin(b*Tau*.5)*Tau*.5*std::cos(t*Tau*.5),0,0};
                Point db=delta*t+Point{-7*std::cos(b*Tau*.5)*Tau*.5*std::sin(t*Tau*.5),0,15*Tau*.5*t*std::cos(b*Tau*.5)};
                Point normal=i?dt.Cross(db).Unit():Point{1,0,0};
                if(normal.x<0) normal=normal*(-1);
                out.vertices.push_back({p,normal});
                if(i==N||j==N) continue;
                int k=base+i*(N+1)+j;
                if(i) out.indices.insert(out.indices.end(),{k,k+N+1,k+1});
                out.indices.insert(out.indices.end(),{k+1,k+N+1,k+N+2});
            }
        }
    }

    Mesh()
    {
        Shape(Fur,{-12,0,-34},{1,0,25},23,22,-.22);
        Shape(Velvet,{3,0,1},{3,0,50},30,26);
        Shape(Fur,{12,0,2},{12,0,43},28,23);
        for(double s:{-1.,1.}){
            Shape(Fur,{3,14*s,30},{-4,39*s,85},12,12,.55);
            Shape(Plum,{11,15*s,35},{2,37*s,77},8,7,.6);
            Shape(Rose,{16,17*s,38},{7,33*s,67},4,4,.7);
            for(int i=0;i<3;i++)
                Shape(Velvet,{5,16*s,18.-8*i},{-6,(42.-4*i)*s,20.-13*i},7,8,.72);
            Shape(Ink,{31,12*s,15},{31,16*s,32},8,5);
            Shape(Amber,{34,12*s,16},{34,16*s,31},5.9,3.8);
            Shape(Ink,{39.3,13*s,18},{39.3,15*s,29},1.65,1.25);
            Shape(Pearl,{40.5,15*s,24},{40.5,15*s,28},1.6,1.6);
            Shape(Fur,{36,4*s,26},{29,24*s,36},3.8,3.8,.3);
            Shape(Pearl,{32,8*s,12},{32,7*s,0},2.9,2.7,.73);
            Shape(Velvet,{-5,10*s,-19},{-15,17*s,-43},5,5,.35);
            for(int i=-1;i<=1;i++) Shape(Brass,{-14,17*s+3*i,-39},{-7,17*s+4*i,-47},1.6,1.6,.65);
            for(int i=0;i<5;i++)
                Shape(i%2?Velvet:Plum,{14,(i*4.+1)*s,4},{22,(i*6.+1)*s,-31.+i*3},6,7,.68);
        }
        Shape(Ink,{32,0,19},{36,0,11},5,4,.55);
        Shape(Brass,{26,0,-4},{26,0,-23},8,4);
        Shape(Rose,{30,0,-6},{30,0,-21},5,3);
        Wing(-1); Wing(1);
    }
};
}
