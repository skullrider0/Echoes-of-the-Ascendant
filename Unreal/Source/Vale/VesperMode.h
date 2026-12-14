#pragma once

#include "CoreMinimal.h"
#include "GameFramework/GameModeBase.h"
#include "GameFramework/Pawn.h"
#include "GameFramework/HUD.h"
#include "Duel.h"
#include "VesperMode.generated.h"

class UCameraComponent;
class UProceduralMeshComponent;

UCLASS()
class VALE_API AVesperMode : public AGameModeBase
{
    GENERATED_BODY()
public:
    AVesperMode();
    virtual void RestartPlayer(AController* NewPlayer) override;
};

UCLASS()
class VALE_API AVesperHUD : public AHUD
{
    GENERATED_BODY()
public:
    virtual void DrawHUD() override;
};

UCLASS()
class VALE_API AVesperPawn : public APawn
{
    GENERATED_BODY()
public:
    AVesperPawn();
    virtual void BeginPlay() override;
    virtual void Tick(float DeltaSeconds) override;
    Nightwing::Duel Fight;
private:
    UPROPERTY() TObjectPtr<UCameraComponent> Camera;
    UPROPERTY() TObjectPtr<USceneComponent> Bat;
    UPROPERTY() TArray<TObjectPtr<UProceduralMeshComponent>> Joints;
    UPROPERTY() TObjectPtr<UStaticMesh> BlockMesh;
    UPROPERTY() TObjectPtr<UMaterialInterface> Paint;
    UPROPERTY() TObjectPtr<USceneComponent> Blade;
    FVector DivePoint=FVector::ZeroVector;
    FVector RollDirection=FVector::ZeroVector;
    float Heading=0, Tilt=0;
    void ResetFight();
    void BuildCreature();
    void BuildHall();
    void Block(USceneComponent* Parent,FVector Position,FVector Size,uint32 Hex);
};
