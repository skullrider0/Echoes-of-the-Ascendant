#include "VesperMode.h"
#include "Nightwing.h"
#include "ProceduralMeshComponent.h"
#include "Camera/CameraComponent.h"
#include "Components/StaticMeshComponent.h"
#include "Components/PointLightComponent.h"
#include "Engine/Canvas.h"
#include "Engine/StaticMesh.h"
#include "Engine/World.h"
#include "GameFramework/PlayerController.h"
#include "InputCoreTypes.h"
#include "Materials/MaterialInstanceDynamic.h"
#include "Materials/MaterialInterface.h"
#include "Modules/ModuleManager.h"
#include "UObject/ConstructorHelpers.h"

IMPLEMENT_PRIMARY_GAME_MODULE(FDefaultGameModuleImpl, Vale, "Vale");

namespace
{
FLinearColor Tint(uint32 Hex)
{
    return FLinearColor::FromSRGBColor(FColor((Hex>>16)&255,(Hex>>8)&255,Hex&255));
}
FVector Vec(Nightwing::Point P){return FVector(P.x,P.y,P.z);}
}

AVesperMode::AVesperMode()
{
    DefaultPawnClass=AVesperPawn::StaticClass();
    HUDClass=AVesperHUD::StaticClass();
}
void AVesperMode::RestartPlayer(AController* NewPlayer)
{
    if(NewPlayer && !NewPlayer->GetPawn())
        RestartPlayerAtTransform(NewPlayer,FTransform::Identity);
}

AVesperPawn::AVesperPawn()
{
    PrimaryActorTick.bCanEverTick=true;
    SetRootComponent(CreateDefaultSubobject<USceneComponent>(TEXT("Feet")));
    Camera=CreateDefaultSubobject<UCameraComponent>(TEXT("View"));
    Camera->SetupAttachment(GetRootComponent());
    Camera->SetRelativeLocation(FVector(0,0,155));
    Blade=CreateDefaultSubobject<USceneComponent>(TEXT("Hilt"));
    Blade->SetupAttachment(Camera);
    Blade->SetRelativeLocation(FVector(42,28,-28));
    Bat=CreateDefaultSubobject<USceneComponent>(TEXT("Nightwing"));
    Bat->SetupAttachment(GetRootComponent());
    Bat->SetAbsolute(true,true,true);
    for(int32 I=0;I<3;I++){
        auto* Joint=CreateDefaultSubobject<UProceduralMeshComponent>(*FString::Printf(TEXT("Part%d"),I));
        Joint->SetupAttachment(Bat);
        Joint->SetCollisionEnabled(ECollisionEnabled::NoCollision);
        Joints.Add(Joint);
    }
    static ConstructorHelpers::FObjectFinder<UStaticMesh> Cube(TEXT("/Engine/BasicShapes/Cube.Cube"));
    static ConstructorHelpers::FObjectFinder<UMaterialInterface> Base(TEXT("/Engine/BasicShapes/BasicShapeMaterial.BasicShapeMaterial"));
    BlockMesh=Cube.Object;
    Paint=Base.Object;
}

void AVesperPawn::BuildCreature()
{
    const Nightwing::Mesh Model;
    for(int32 I=0;I<3;I++){
        for(int32 J=0;J<Nightwing::PaintCount;J++){
            const auto& Part=Model.parts[I][J];
            if(Part.indices.empty()) continue;
            TArray<FVector> Vertices,Normals;
            TArray<int32> Indices;
            for(auto V:Part.vertices){
                Vertices.Add(Vec(V.p));
                Normals.Add(Vec(V.n));
            }
            // Orient each front face for Unreal. Membranes also need a reverse side.
            for(size_t K=0;K<Part.indices.size();K+=3){
                int32 A=Part.indices[K], B=Part.indices[K+1], C=Part.indices[K+2];
                const FVector Cross=FVector::CrossProduct(Vertices[B]-Vertices[A],Vertices[C]-Vertices[A]);
                if(FVector::DotProduct(Cross,Normals[A]+Normals[B]+Normals[C])>0) Swap(B,C);
                Indices.Append({A,B,C});
                if(I && (J==Nightwing::Plum || J==Nightwing::Rose)) Indices.Append({A,C,B});
            }
            Joints[I]->CreateMeshSection(J,Vertices,Indices,Normals,TArray<FVector2D>(),TArray<FColor>(),TArray<FProcMeshTangent>(),false);
            auto* Mat=Joints[I]->CreateDynamicMaterialInstance(J,Paint);
            if(Mat) Mat->SetVectorParameterValue(TEXT("Color"),Tint(Nightwing::Palette[J]));
        }
    }
}

void AVesperPawn::Block(USceneComponent* Parent,FVector Position,FVector Size,uint32 Hex)
{
    auto* Piece=NewObject<UStaticMeshComponent>(this);
    Piece->SetupAttachment(Parent);
    Piece->SetStaticMesh(BlockMesh);
    Piece->SetCollisionEnabled(ECollisionEnabled::NoCollision);
    Piece->SetRelativeLocation(Position);
    Piece->SetRelativeScale3D(Size/100.);
    Piece->RegisterComponent();
    if(auto* Mat=Piece->CreateDynamicMaterialInstance(0,Paint))
        Mat->SetVectorParameterValue(TEXT("Color"),Tint(Hex));
}

void AVesperPawn::BuildHall()
{
    auto* Hall=NewObject<USceneComponent>(this);
    Hall->SetupAttachment(GetRootComponent());
    Hall->SetAbsolute(true,true,true);
    Hall->RegisterComponent();
    Block(Hall,{0,0,-10},{2200,1800,20},0x34344a);
    Block(Hall,{0,0,660},{2200,1800,20},0x241a34);
    Block(Hall,{0,0,1},{2200,320,2},0x77213b);
    for(double S:{-1.,1.}){
        Block(Hall,{0,S*152,3},{2200,6,2},0xd6a456);
        Block(Hall,{S*1100,0,320},{24,1800,660},0x4b3959);
        Block(Hall,{0,S*900,320},{2200,24,660},0x4b3959);
        for(int I=-3;I<=3;I++){
            const double X=I*310.;
            Block(Hall,{X,S*820,320},{72,72,640},0x79647b);
            for(double Z:{35.,575.}) Block(Hall,{X,S*820,Z},{100,100,52},0xc29458);
            Block(Hall,{X+150,S*876,375},{135,12,390},0x76203f);
            Block(Hall,{X+150,S*864,375},{9,10,390},0xc29458);
        }
        for(int I=-2;I<=2;I++){
            Block(Hall,{S*1076,I*300.,350},{18,150,450},0x842050);
            Block(Hall,{S*1062,I*300.,350},{14,8,450},0xd49950);
        }
        for(double X:{-610.,0.,610.}){
            auto* Light=NewObject<UPointLightComponent>(this);
            Light->SetupAttachment(Hall);
            Light->SetRelativeLocation({X,S*350,355});
            Light->SetMobility(EComponentMobility::Movable);
            Light->SetLightColor(Tint(S>0?0xffbd96:0x96c4ff));
            Light->SetIntensity(11000.f);
            Light->SetAttenuationRadius(1250.f);
            Light->SetCastShadows(X==0);
            Light->RegisterComponent();
        }
    }
    Block(Blade,{0,0,39},{4,2,76},0xb8eaff);
    Block(Blade,{0,0,3},{3,25,4},0xe2ad60);
    Block(Blade,{0,0,-9},{3,4,19},0x543441);
}

void AVesperPawn::ResetFight()
{
    Fight=Nightwing::Duel{};
    Heading=Tilt=0;
    SetActorLocation(FVector(-440,0,0));
    Bat->SetWorldLocationAndRotation(FVector(380,0,160),FRotator(0,180,0));
    Bat->SetVisibility(true,true);
}

void AVesperPawn::BeginPlay()
{
    Super::BeginPlay();
    BuildHall();
    BuildCreature();
    ResetFight();
}

void AVesperPawn::Tick(float DeltaSeconds)
{
    Super::Tick(DeltaSeconds);
    auto* PC=Cast<APlayerController>(GetController());
    if(!PC) return;
    if(PC->WasInputKeyJustPressed(EKeys::R)) ResetFight();
    if(Fight.Ended()) return;
    const float Dt=FMath::Min(.05f,DeltaSeconds);
    float MX=0,MY=0;
    PC->GetInputMouseDelta(MX,MY);
    Heading+=MX*.16f;
    Tilt=FMath::Clamp(Tilt+MY*.16f,-65.f,65.f);
    Camera->SetRelativeRotation(FRotator(Tilt,Heading,0));
    const FVector Forward=FRotator(0,Heading,0).Vector();
    const FVector Right=FVector::CrossProduct(FVector::UpVector,Forward);
    FVector Move=(Forward*(PC->IsInputKeyDown(EKeys::W)-PC->IsInputKeyDown(EKeys::S))+
                  Right*(PC->IsInputKeyDown(EKeys::D)-PC->IsInputKeyDown(EKeys::A))).GetSafeNormal();
    const bool Evade=PC->WasInputKeyJustPressed(EKeys::SpaceBar);
    if(Evade && Fight.dodge<=0) RollDirection=Move.IsNearlyZero()?-Forward:Move;
    FVector Pos=GetActorLocation();
    FVector Enemy=Bat->GetComponentLocation();
    FVector ToBat=(Enemy-Pos).GetSafeNormal2D();
    const auto Old=Fight.state;
    Fight.Advance(Dt,float(FVector::Dist2D(Pos,Enemy)),float(FVector::DotProduct(ToBat,Forward)),
                  PC->WasInputKeyJustPressed(EKeys::LeftMouseButton),Evade);
    Pos+=(Fight.dodge>.78f?RollDirection*900.:Move*420.)*Dt;
    Pos.X=FMath::Clamp(Pos.X,-975.,975.);
    Pos.Y=FMath::Clamp(Pos.Y,-705.,705.);
    SetActorLocation(Pos);
    using D=Nightwing::Duel;
    if(Old!=D::Dive && Fight.state==D::Dive) DivePoint=Pos;
    if(Fight.state==D::Approach) Enemy-=ToBat*Dt*235.;
    if(Fight.state==D::Dive) Enemy+=(DivePoint-Enemy).GetSafeNormal2D()*Dt*840.;
    if(Fight.state==D::Recover && Fight.time<.62f) Enemy+=ToBat*Dt*275.;
    Enemy.X=FMath::Clamp(Enemy.X,-880.,880.);
    Enemy.Y=FMath::Clamp(Enemy.Y,-610.,610.);
    Enemy.Z=155+FMath::Sin(Fight.clock*4)*13+(Fight.state==D::Telegraph?42:0);
    Bat->SetWorldLocationAndRotation(Enemy,FRotator(Fight.wound*100.,(-ToBat).Rotation().Yaw,0));
    const float Flap=FMath::Sin(Fight.clock*14)*33;
    for(int I=1;I<=2;I++) Joints[I]->SetRelativeRotation(FRotator(0,0,I==1?Flap:-Flap));
    Bat->SetVisibility(Fight.enemy>0,true);
    const float Swing=FMath::Sin(Fight.cooldown/.46f*PI);
    Blade->SetRelativeRotation(FRotator(-25+Fight.draw*165,0,22-Swing*115));
}

void AVesperHUD::DrawHUD()
{
    Super::DrawHUD();
    auto* P=Cast<AVesperPawn>(GetOwningPawn());
    if(!P || !Canvas) return;
    auto& F=P->Fight;
    const float X=Canvas->SizeX*.5f;
    DrawRect(FLinearColor::Black,X-160,44,320,9);
    DrawRect(FLinearColor(.9f,.08f,.22f),X-160,44,320*F.enemy/120.f,9);
    DrawText(TEXT("CASTLE VESPER     /     NIGHTWING"),FLinearColor::White,X-120,18);
    DrawText(FString::Printf(TEXT("HP  %d      WASD  Move     LMB  Slash     Space  Dodge     R  Restart"),F.hp),
             FLinearColor::White,28,Canvas->SizeY-50);
    DrawRect(FLinearColor::White,X-2,Canvas->SizeY*.5f,4,4);
    FString Message;
    if(F.Ended()) Message=F.enemy==0?TEXT("Victory    /    R to retry"):TEXT("Defeated    /    R to retry");
    else if(F.state==Nightwing::Duel::Telegraph) Message=TEXT("Dive incoming    /    Dodge");
    else if(F.draw>0) Message=TEXT("Drawing blade");
    DrawText(Message,FLinearColor::Yellow,X-87,73);
}
