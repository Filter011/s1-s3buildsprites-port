; ===========================================================================
; ---------------------------------------------------------------------------
; Object code execution subroutine
; 
; output:
;	d7.l = OST index of last object (must not be changed by any object)
;	a0 = address of OST of last object
; ---------------------------------------------------------------------------

ExecuteObjects:
		lea	(v_objspace).w,a0			; set address for object RAM
		moveq	#(v_objspace_end-v_objspace)/object_size-1,d7 ; $80 objects - 1
		moveq	#0,d0					; clear d0
		cmpi.b	#6,(v_player+obRoutine).w		; is Sonic dying?
		bhs.s	.sonic_dead				; if yes, branch to alternate logic

; loc_D348:
.run_object:
		move.b	(a0),d0					; load object ID from RAM
		beq.s	.next_object				; if ID is 0, this is an empty object slot, branch
		add.w	d0,d0					; quadruple for...
		add.w	d0,d0					; ...long-based indexing
		movea.l	Obj_Index-4(pc,d0.w),a1			; find relevant object pointer (minus -4 because entries skip ID 00)
		jsr	(a1)					; run the object's code
		moveq	#0,d0					; clear d0 for next loop

	; loc_D358:
	.next_object:
		lea	object_size(a0),a0			; increase a0 to go to next object entry ($40 bytes)
		dbf	d7,.run_object				; loop until all objects have been executed
		rts						; return
; ===========================================================================

; Separate logic while Sonic is dying, used to freeze level objects in place
; while still executing reserved objects normally (mainly Sonic himself).

; loc_D362:
.sonic_dead:
		moveq	#(v_lvlobjspace-v_objspace)/object_size-1,d7 ; run first 32 objects normally (reserved objects like Sonic)
		bsr.s	.run_object				; execute those objects and return here

		moveq	#(v_lvlobjend-v_lvlobjspace)/object_size-1,d7 ; run the remaining 96 objects in display-only mode
; loc_D368:
.display_object:
		moveq	#0,d0					; clear d0
		move.b	obID(a0),d0				; load object ID from RAM
		beq.s	.next_object_displayonly		; if ID is 0, this is an empty object slot, branch

		static_assert (sprite_rendered_bit=7),ASSERT_BIT_EQ_7

		tst.b	obRender(a0)				; was object on-screen as Sonic died?
		bpl.s	.next_object_displayonly		; if not, branch
		bsr.w	DisplaySprite				; keep displaying the object as Sonic dies but don't execute it

	; loc_D378:
	.next_object_displayonly:
		lea	object_size(a0),a0			; increase a0 to go to next object entry ($40 bytes)
		dbf	d7,.display_object			; loop until all objects have been executed
		rts						; return
; End of function ExecuteObjects

; ===========================================================================
; ---------------------------------------------------------------------------
; Object pointers
; ---------------------------------------------------------------------------
Obj_Index:

objptr:	macro objectpointer,{INTLABEL}
__LABEL__:	label	((*-Obj_Index)/4)+1
		dc.l	objectpointer
		endm

; ---------------------------------------------------------------------------
; ID label:	non-zero index byte (see ID value)
; Object label:	main label to the actual object source

; ID label			Object label		  ID value
id_SonicPlayer:		objptr	SonicPlayer		; 01
id_Obj02:		objptr	NullObject		; 02
id_Obj03:		objptr	NullObject		; 03
id_Obj04:		objptr	NullObject		; 04
id_Obj05:		objptr	NullObject		; 05
id_Obj06:		objptr	NullObject		; 06
id_Obj07:		objptr	NullObject		; 07
id_Splash:		objptr	Splash			; 08
id_SonicSpecial:	objptr	SonicSpecial		; 09
id_DrownCount:		objptr	DrownCount		; 0A
id_Pole:		objptr	Pole			; 0B
id_FlapDoor:		objptr	FlapDoor		; 0C
id_Signpost:		objptr	Signpost		; 0D
id_TitleSonic:		objptr	TitleSonic		; 0E
id_PSBTM:		objptr	PSBTM			; 0F
	if UnusedOptimization
id_Obj10:		objptr	NullObject		; 10
	else
id_AnimTest:		objptr	AnimTest		; 10
	endif
id_Bridge:		objptr	Bridge			; 11
id_SpinningLight:	objptr	SpinningLight		; 12
id_LavaMaker:		objptr	LavaMaker		; 13
id_LavaBall:		objptr	LavaBall		; 14
id_SwingingPlatform:	objptr	SwingingPlatform	; 15
id_Harpoon:		objptr	Harpoon			; 16
id_Helix:		objptr	Helix			; 17
id_BasicPlatform:	objptr	BasicPlatform		; 18
	if UnusedOptimization
id_Obj19:		objptr	NullObject		; 19
	else
id_RollingBall:		objptr	RollingBall		; 19
	endif
id_CollapseLedge:	objptr	CollapseLedge		; 1A
id_WaterSurface:	objptr	WaterSurface		; 1B
id_Scenery:		objptr	Scenery			; 1C
id_GrassSwitch:		objptr	GrassSwitch		; 1D
id_BallHog:		objptr	BallHog			; 1E
id_Crabmeat:		objptr	Crabmeat		; 1F
id_Cannonball:		objptr	Cannonball		; 20
id_HUD:			objptr	HUD			; 21
id_BuzzBomber:		objptr	BuzzBomber		; 22
id_Missile:		objptr	Missile			; 23
	if UnusedOptimization
id_Obj24:		objptr	NullObject		; 24
	else
id_UnusedExplosion:	objptr	UnusedExplosion		; 24
	endif
id_Rings:		objptr	Rings			; 25
id_Monitor:		objptr	Monitor			; 26
id_ExplosionItem:	objptr	ExplosionItem		; 27
id_Animals:		objptr	Animals			; 28
id_Points:		objptr	Points			; 29
id_AutoDoor:		objptr	AutoDoor		; 2A
id_Chopper:		objptr	Chopper			; 2B
id_Jaws:		objptr	Jaws			; 2C
id_Burrobot:		objptr	Burrobot		; 2D
id_PowerUp:		objptr	PowerUp			; 2E
id_LargeGrass:		objptr	LargeGrass		; 2F
id_GlassBlock:		objptr	GlassBlock		; 30
id_ChainStomp:		objptr	ChainStomp		; 31
id_Button:		objptr	Button			; 32
id_PushBlock:		objptr	PushBlock		; 33
id_TitleCard:		objptr	TitleCard		; 34
id_GrassFire:		objptr	GrassFire		; 35
id_Spikes:		objptr	Spikes			; 36
id_RingLoss:		objptr	RingLoss		; 37
id_ShieldItem:		objptr	ShieldItem		; 38
id_GameOverCard:	objptr	GameOverCard		; 39
id_GotThroughCard:	objptr	GotThroughCard		; 3A
id_PurpleRock:		objptr	PurpleRock		; 3B
id_SmashWall:		objptr	SmashWall		; 3C
id_BossGreenHill:	objptr	BossGreenHill		; 3D
id_Prison:		objptr	Prison			; 3E
id_Explosion:		objptr	Explosion		; 3F
id_MotoBug:		objptr	MotoBug			; 40
id_Springs:		objptr	Springs			; 41
id_Newtron:		objptr	Newtron			; 42
id_Roller:		objptr	Roller			; 43
id_EdgeWalls:		objptr	EdgeWalls		; 44
	if UnusedOptimization
id_Obj45:		objptr	NullObject		; 45
	else
id_SideStomp:		objptr	SideStomp		; 45
	endif
id_MarbleBrick:		objptr	MarbleBrick		; 46
id_Bumper:		objptr	Bumper			; 47
id_BossBall:		objptr	BossBall		; 48
id_WaterSound:		objptr	WaterSound		; 49
	if UnusedOptimization
id_Obj4A:		objptr	NullObject		; 4A
	else
id_VanishSonic:		objptr	VanishSonic		; 4A
	endif
id_GiantRing:		objptr	GiantRing		; 4B
id_GeyserMaker:		objptr	GeyserMaker		; 4C
id_LavaGeyser:		objptr	LavaGeyser		; 4D
id_LavaWall:		objptr	LavaWall		; 4E
	if UnusedOptimization
id_Obj4F:		objptr	NullObject		; 4F
	else
id_Splats:		objptr	Splats			; 4F
	endif
id_Yadrin:		objptr	Yadrin			; 50
id_SmashBlock:		objptr	SmashBlock		; 51
id_MovingBlock:		objptr	MovingBlock		; 52
id_CollapseFloor:	objptr	CollapseFloor		; 53
id_LavaTag:		objptr	LavaTag			; 54
id_Basaran:		objptr	Basaran			; 55
id_FloatingBlock:	objptr	FloatingBlock		; 56
id_SpikeBall:		objptr	SpikeBall		; 57
id_BigSpikeBall:	objptr	BigSpikeBall		; 58
id_Elevator:		objptr	Elevator		; 59
id_CirclingPlatform:	objptr	CirclingPlatform	; 5A
id_Staircase:		objptr	Staircase		; 5B
id_Pylon:		objptr	Pylon			; 5C
id_Fan:			objptr	Fan			; 5D
id_Seesaw:		objptr	Seesaw			; 5E
id_Bomb:		objptr	Bomb			; 5F
id_Orbinaut:		objptr	Orbinaut		; 60
id_LabyrinthBlock:	objptr	LabyrinthBlock		; 61
id_Gargoyle:		objptr	Gargoyle		; 62
id_LabyrinthConvey:	objptr	LabyrinthConvey		; 63
id_Bubble:		objptr	Bubble			; 64
id_Waterfall:		objptr	Waterfall		; 65
id_Junction:		objptr	Junction		; 66
id_RunningDisc:		objptr	RunningDisc		; 67
id_Conveyor:		objptr	Conveyor		; 68
id_SpinPlatform:	objptr	SpinPlatform		; 69
id_Saws:		objptr	Saws			; 6A
id_ScrapStomp:		objptr	ScrapStomp		; 6B
id_VanishPlatform:	objptr	VanishPlatform		; 6C
id_Flamethrower:	objptr	Flamethrower		; 6D
id_Electro:		objptr	Electro			; 6E
id_SpinConvey:		objptr	SpinConvey		; 6F
id_Girder:		objptr	Girder			; 70
id_Invisibarrier:	objptr	Invisibarrier		; 71
id_Teleport:		objptr	Teleport		; 72
id_BossMarble:		objptr	BossMarble		; 73
id_BossFire:		objptr	BossFire		; 74
id_BossSpringYard:	objptr	BossSpringYard		; 75
id_BossBlock:		objptr	BossBlock		; 76
id_BossLabyrinth:	objptr	BossLabyrinth		; 77
id_Caterkiller:		objptr	Caterkiller		; 78
id_Lamppost:		objptr	Lamppost		; 79
id_BossStarLight:	objptr	BossStarLight		; 7A
id_BossSpikeball:	objptr	BossSpikeball		; 7B
id_RingFlash:		objptr	RingFlash		; 7C
id_HiddenBonus:		objptr	HiddenBonus		; 7D
id_SSResult:		objptr	SSResult		; 7E
id_SSRChaos:		objptr	SSRChaos		; 7F
id_ContScrItem:		objptr	ContScrItem		; 80
id_ContSonic:		objptr	ContSonic		; 81
id_ScrapEggman:		objptr	ScrapEggman		; 82
id_FalseFloor:		objptr	FalseFloor		; 83
id_EggmanCylinder:	objptr	EggmanCylinder		; 84
id_BossFinal:		objptr	BossFinal		; 85
id_BossPlasma:		objptr	BossPlasma		; 86
id_EndSonic:		objptr	EndSonic		; 87
id_EndChaos:		objptr	EndChaos		; 88
id_EndSTH:		objptr	EndSTH			; 89
id_CreditsText:		objptr	CreditsText		; 8A
id_EndEggman:		objptr	EndEggman		; 8B
id_TryChaos:		objptr	TryChaos		; 8C

; ---------------------------------------------------------------------------

NullObject:
	if FixBugs
		; It would be safer to have this instruction here, otherwise it would just fall through to ObjectFall
		jmp	(DeleteObject).l
	endif

; ===========================================================================
; ---------------------------------------------------------------------------
; Subroutine to make an object fall downwards, increasingly fast
; ---------------------------------------------------------------------------
gravity:	equ	$38				; gravity constant used by many objects
; ---------------------------------------------------------------------------

ObjectFall:
		move.l	obX(a0),d2				; get object's X-axis position
		move.l	obY(a0),d3				; get object's Y-axis position
		move.w	obVelX(a0),d0				; load horizontal speed
		ext.l	d0					; extend speed to longword
		asl.l	#8,d0					; shift speed up a byte (16.16 fixed point)
		add.l	d0,d2					; add speed to X-axis position

		move.w	obVelY(a0),d0				; load vertical speed
		addi.w	#gravity,obVelY(a0)			; increase vertical speed (apply gravity)
		ext.l	d0					; extend speed to longword
		asl.l	#8,d0					; shift speed up a byte (16.16 fixed point)
		add.l	d0,d3					; add speed to Y-axis position

		move.l	d2,obX(a0)				; update X-axis position
		move.l	d3,obY(a0)				; update Y-axis position
		rts						; return
; End of function ObjectFall


; ===========================================================================
; ---------------------------------------------------------------------------
; Subroutine translating object speed to update object position.
; Identical to ObjectFall, but without applying gravity.
; ---------------------------------------------------------------------------

SpeedToPos:
		move.l	obX(a0),d2				; get object's X-axis position
		move.l	obY(a0),d3				; get object's Y-axis position
		move.w	obVelX(a0),d0				; load horizontal speed
		ext.l	d0					; extend speed to longword
		asl.l	#8,d0					; shift speed up a byte (16.16 fixed point)
		add.l	d0,d2					; add speed to X-axis position

		move.w	obVelY(a0),d0				; load vertical speed
		ext.l	d0					; extend speed to longword
		asl.l	#8,d0					; shift speed up a byte (16.16 fixed point)
		add.l	d0,d3					; add speed to Y-axis position

		move.l	d2,obX(a0)				; update X-axis position
		move.l	d3,obY(a0)				; update Y-axis position
		rts						; return
; End of function SpeedToPos

; ===========================================================================
; ---------------------------------------------------------------------------
; Subroutine to display a sprite/object, when a0 is the object RAM
; ---------------------------------------------------------------------------

DisplaySprite:
		lea	(v_spritequeue).w,a1			; load sprite priority layer buffer
		move.w	obPriority(a0),d0			; d0 = priority level * $100 (lower byte ignored)
		lsr.w	#8-spritelayer_size_bits,d0		; d0 = priority level * spritequeue_layersize (lower bits ignored)
		andi.w	#spritelayer_size*(spritelayer_num-1),d0 ; mask to possible offset starts per layer ($80*7=$380)
		adda.w	d0,a1					; jump to start of appropriate priority layer
		cmpi.w	#spritelayer_size-2,(a1)		; is this sprite priority layer full? ($7E bytes)
		bhs.s	.return					; if yes, drop queuing this sprite
		addq.w	#2,(a1)					; increment sprite counter
		adda.w	(a1),a1					; jump to empty position
		move.w	a0,(a1)					; insert RAM address for object

	.return:
		rts						; return
; End of function DisplaySprite

; ===========================================================================
; ---------------------------------------------------------------------------
; Subroutine to display a 2nd sprite/object, when a1 is the object RAM
; ---------------------------------------------------------------------------

; DisplaySprite1: <-- old misnomer
DisplaySprite2:
		lea	(v_spritequeue).w,a2			; load sprite priority layer buffer
		move.w	obPriority(a1),d0			; d0 = priority level * $100 (lower byte ignored)
		lsr.w	#8-spritelayer_size_bits,d0		; d0 = priority level * spritequeue_layersize (lower bits ignored)
		andi.w	#spritelayer_size*(spritelayer_num-1),d0 ; mask to possible offset starts per layer ($80*7=$380)
		adda.w	d0,a2					; jump to start of appropriate priority layer
		cmpi.w	#spritelayer_size-2,(a2)		; is this sprite priority layer full? ($7E bytes)
		bhs.s	.return					; if yes, drop queuing this sprite
		addq.w	#2,(a2)					; increment sprite counter
		adda.w	(a2),a2					; jump to empty position
		move.w	a1,(a2)					; insert RAM address for object

	.return:
		rts						; return
; End of function DisplaySprite2

; ===========================================================================
; ---------------------------------------------------------------------------
; Subroutine to delete an object
;
; input:
;	a0 = pointer to object to delete (DeleteObject)
;	a1 = pointer to object to delete (DeleteChild)
; ---------------------------------------------------------------------------

DeleteObject:
		movea.l	a0,a1					; move self object RAM address a0 to a1
; ---------------------------------------------------------------------------

DeleteChild:	; object is already in a1
		moveq	#0,d1					; overwrite with zeroes
		moveq	#object_size/4-1,d0			; cover all $40 bytes of object RAM slot
DelObj_Loop:	move.l	d1,(a1)+				; clear the object RAM
		dbf	d0,DelObj_Loop				; repeat for length of object RAM
		rts						; deletion done
; End of function DeleteObject

; ===========================================================================

; ---------------------------------------------------------------------------
; Subroutine to convert mappings (etc) into proper Mega Drive sprites
; and queue them into a linked sprite buffer table (transferred in VBlank).
; ---------------------------------------------------------------------------

BuildSprites:
		moveq	#sprites_max-1,d7			; d7 is the sprite limit -1
		moveq	#0,d6					; d6 will be used as counter for total rendered sprites
		lea	(v_spritequeue).w,a5
		lea	(v_screenposx).w,a3			; load camera for coordinate system
		lea	(v_spritetablebuffer).w,a6

.priorityLoop:
		tst.w	(a5)					; are there objects left to draw in current priority layer?
		beq.w	.nextPriority				; if not, go to next priority layer
		lea	2(a5),a4

	.objectLoop:
		movea.w	(a4)+,a0				; load object's address in RAM
		andi.b	#~(sprite_rendered)&$FF,obRender(a0)	; set object as not visible

	; --- Coordinate system ---
		move.b	obRender(a0),d6
		move.w	obX(a0),d0
		move.w	obY(a0),d1
		btst	#6,d6					; is the multi-draw/sub-sprites flag set?
		bne.w	BuildSprites_MultiDraw			; if yes, branch to multi-sprite drawing logic
		btst	#sprite_cam_field_bit,d6		; get drawing coordinate system in render flags (bit 2-3)
		beq.s	.screenCoords				; branch if 0 (on-screen positioning coordinate system)

	; --- Screen bounds check for X-position ---
		moveq	#0,d2
		move.b	obActWid(a0),d2				; get display width
		sub.w	(a3),d0					; subtract camera X-position
		move.w	d0,d3
		add.w	d2,d3					; d1 = obX - cameraX + obActWid
		bmi.s	.skipObject				; if underflowed, left edge is out of bounds
		move.w	d0,d3
		sub.w	d2,d3					; d1 = obX - cameraX - obActWid
		cmpi.w	#screen_width,d3			; is result greater than screen width?
		bge.s	.skipObject				; if yes, right edge is out of bounds
		addi.w	#$80,d0					; add VDP sprite start

	; --- Screen bounds check for Y-position ---
		sub.w	4(a3),d1				; subtract camera Y-position
		btst	#sprite_customheight_bit,d6		; is custom height flag set?
		beq.s	.assumeHeight				; if not, assume height instead

		move.b	obHeight(a0),d2				; use custom height
		add.w	d2,d1					; d1 = obY - cameraY + obHeight
		andi.w	#$7FF,d1
		move.w	d2,d3
		add.w	d2,d2
		addi.w	#screen_height,d2
		cmp.w	d2,d1					; is result greater than screen height?
		bhs.s	.skipObject				; if yes, bottom edge is out of bounds
		addi.w	#$80,d1					; add VDP sprite start
		sub.w	d3,d1
		bra.s	.drawObject
; ---------------------------------------------------------------------------

	.screenCoords:
		move.w	obScreenY(a0),d1			; special variable for screen Y
		bra.s	.drawObject
; ---------------------------------------------------------------------------

	.assumeHeight:
		.ah:	equ 32					; assumed height = 32px ($20)
		addi.w	#$80,d1
		cmpi.w	#$80-.ah,d1				; is top Y-position with assumed height out of bounds?
		blo.s	.skipObject				; if yes, branch
		cmpi.w	#$80+screen_height+.ah,d1		; is bottom Y-position with assumed height out of bounds?
		bhs.s	.skipObject				; if yes, branch

	; --- Load sprite mappings ---
	.drawObject:
		ori.b	#sprite_rendered,obRender(a0)		; set object as visible

		tst.w	d7					; has the sprite limit been reached?
		bmi.s	.skipObject				; if so, branch

		movea.l	obMap(a0),a1

		moveq	#1-1,d4					; write only one sprite for raw-mappings
		btst	#sprite_rawmappings_bit,d6		; is "raw-mappings" flag on?
		bne.s	.drawFrame				; if yes, branch (assume mappings point to a single sprite piece)

		move.b	obFrame(a0),d4
		add.w	d4,d4
		adda.w	(a1,d4.w),a1				; get mappings frame address
		move.w	(a1)+,d4				; get number of sprite pieces in frame
		subq.w	#1,d4					; subtract 1 for dbf
		bmi.s	.skipObject				; skip rendering if mapping was blank

	; --- Do the actual sprite mapping rendering ---
	.drawFrame:
		move.w	obGfx(a0),d5				; get VRAM settings for object (art tile, palette line, priority flag)
		bsr.w	BuildSpr_Draw

	.skipObject:
		subq.w	#2,(a5)					; decrement number of objects left
		bne.w	.objectLoop				; if entries remain, loop

.nextPriority:
		lea	spritelayer_size(a5),a5			; advance to next layer (each layer is $80 bytes)
	if ((v_spritequeue_end)&$8000)=0
		cmpa.l	#v_spritequeue_end,a5			; has the end of the sprite queue been reached?
	else
		cmpa.w	#v_spritequeue_end,a5			; has the end of the sprite queue been reached?
	endif
		blo.w	.priorityLoop				; if not, go to the next layer
		move.w	d7,d6					; get sprite number and move it to a seperate register
		bmi.s	.spriteLimitReached			; if sprite limit is reached, branch
		moveq	#0,d0					; clear d0

.spriteTableLoop:
		move.w	d0,(a6)					; write d0 to the sprite table
		addq.w	#8,a6					; go to the next 8 bytes in the sprite table
		dbf	d7,.spriteTableLoop			; loop until sprite number has reached -1

.spriteLimitReached:
		subi.w	#sprites_max-1,d6			; subtract the sprite limit -1 from the copied sprite number
		neg.w	d6					; negate the value
		move.b	d6,(v_spritecount).w			; write number of rendered sprites to debug var

		tst.b	(f_spritemask).w			; is the spritemask flag set?
		beq.s	.return					; if not, return
		cmpi.b	#6,(v_player+obRoutine).w		; has Sonic just died?
		bhs.s	.dead					; if so, do not disable the spritemask flag
		clr.b	(f_spritemask).w			; disable the spritemask flag

.dead:
		lea	(v_spritetablebuffer-4).w,a0		; set sprite table location
		move.w	#$7C0,d0				; set horizontal position
		moveq	#sprites_max-2,d1			; set the sprite limit - 2

.spritemaskLoop:
		addq.w	#8,a0					; go to the next 8 bytes of the sprite table
		cmp.w	(a0),d0					; is the horizontal position equal to $7C0?
		dbeq	d1,.spritemaskLoop			; if so, loop
		bne.s	.return					; if not, return
		move.w	#1,2(a0)				; write $0001 to the vertical position
		clr.w	8+2(a0)					; clear the next sprite's vertical position
		subq.w	#1,d1					; decrease sprite limit number
		bpl.s	.spritemaskLoop				; if still positive, loop

.return:
		rts

BuildSprites_MultiDraw:
		btst	#sprite_cam_field_bit,d6		; is this to be positioned by screen coordinates?
		bne.s	loc_1AEA2				; if it is, branch
		moveq	#0,d2

		; check if object is within X bounds
		move.b	obActWid(a0),d2
		subi.w	#128,d0
		move.w	d0,d3
		add.w	d2,d3
		bmi.w	BuildSprites.skipObject
		move.w	d0,d3
		sub.w	d2,d3
		cmpi.w	#screen_width,d3
		bge.w	BuildSprites.skipObject
		addi.w	#128,d0

		; check if object is within Y bounds
		move.b	obHeight(a0),d2
		subi.w	#128,d1
		move.w	d1,d3
		add.w	d2,d3
		bmi.w	BuildSprites.skipObject
		move.w	d1,d3
		sub.w	d2,d3
		cmpi.w	#screen_height,d3
		bge.w	BuildSprites.skipObject
		addi.w	#128,d1
		bra.s	loc_1AEE4
; ---------------------------------------------------------------------------

loc_1AEA2:
		moveq	#0,d2
		move.b	obActWid(a0),d2
		sub.w	(a3),d0
		move.w	d0,d3
		add.w	d2,d3
		bmi.w	BuildSprites.skipObject
		move.w	d0,d3
		sub.w	d2,d3
		cmpi.w	#screen_width,d3
		bge.w	BuildSprites.skipObject
		addi.w	#128,d0
		sub.w	4(a3),d1
		move.b	obHeight(a0),d2
		add.w	d2,d1
		andi.w	#$7FF,d1
		move.w	d2,d3
		add.w	d2,d2
		addi.w	#screen_height,d2
		cmp.w	d2,d1
		bhs.w	BuildSprites.skipObject
		addi.w	#128,d1
		sub.w	d3,d1

loc_1AEE4:
		ori.b	#sprite_rendered,obRender(a0)
		tst.w	d7
		bmi.w	BuildSprites.skipObject
		move.w	obGfx(a0),d5
		movea.l	obMap(a0),a2
		moveq	#0,d4
		move.b	obFrame(a0),d4
		beq.s	loc_1AF1C
		add.w	d4,d4
		lea	(a2),a1
		adda.w	(a1,d4.w),a1
		move.w	(a1)+,d4
		subq.w	#1,d4
		bmi.s	loc_1AF1C
		move.w	d6,d3
		jsr	sub_1B070(pc)
		move.w	d3,d6
		tst.w	d7
		bmi.w	BuildSprites.skipObject

loc_1AF1C:
		moveq	#0,d3
		move.b	mainspr_childsprites(a0),d3
		subq.w	#1,d3
		bcs.w	BuildSprites.skipObject
		lea	sub2_x_pos(a0),a0

loc_1AF2A:
		move.w	(a0)+,d0
		move.w	(a0)+,d1
		btst	#sprite_cam_field_bit,d6
		beq.s	loc_1AF46
		sub.w	(a3),d0
		addi.w	#128,d0
		sub.w	4(a3),d1
		addi.w	#128,d1
		andi.w	#$7FF,d1

loc_1AF46:
		addq.w	#1,a0
		moveq	#0,d4
		move.b	(a0)+,d4
		add.w	d4,d4
		lea	(a2),a1
		adda.w	(a1,d4.w),a1
		move.w	(a1)+,d4
		subq.w	#1,d4
		bmi.s	loc_1AF62
		move.w	d6,-(sp)
		jsr	sub_1B070(pc)
		move.w	(sp)+,d6

loc_1AF62:
		tst.w	d7
		dbmi	d3,loc_1AF2A
		bra.w	BuildSprites.skipObject
; End of function BuildSprites


; ===========================================================================
; ---------------------------------------------------------------------------
; Macro for all BuildSpr_Draw functions, to visualize the differences between them.
; All four variants work on the same basic principle, only coming with
; modifications for the flipping.
; 
; input:
;	d1 = number of sprite pieces in mapping minus 1
;	d2 = base Y-position
;	d3 = base X-position
;	d5 = total rendered sprites so far (max 80)
;	a1 = pointer to starting sprite piece in sprite mappings (see breakdown above)
;	a2 = pointer to sprite link buffer (v_spritetablebuffer)
;	a3 = art tile / VRAM setting (obGfx)
;
; Each sprite piece is exactly 5 bytes. See here for a breakdown:
; https://info.sonicretro.org/SCHG:Sonic_the_Hedgehog_(16-bit)/Object_Editing#Mappings_editing
; ---------------------------------------------------------------------------

buildsprite:	macro xflip,yflip

.loopSpritePieces:
	; --- Y-position ---
		move.b	(a1)+,d2				; get relative Y-offset
		if xflip&yflip
			ext.w	d2
			neg.w	d2
			move.b	(a1),d6				; get dimensions of sprite piece
			move.b	sprite_vflip_table(pc,d6.w),d6
			sub.w	d6,d2				; d0 = flipped Y-position
		elseif yflip
			ext.w	d2
			neg.w	d2
			move.b	(a1)+,d6			; get dimensions of sprite piece
			move.b	d6,2(a6)
			move.b	sprite_vflip_table(pc,d6.w),d6
			sub.w	d6,d2				; d0 = flipped Y-position
		else
			ext.w	d2
		endif
		add.w	d1,d2					; add base Y-position
		move.w	d2,(a6)+				; write Y-position to buffer

	; --- Sprite width/height ---
		if xflip
			move.b	(a1)+,d6			; get dimensions of sprite piece (WWHH) (backup for later)
			move.b	d6,(a6)+			; write sprite width to buffer
		elseif yflip
		else
			move.b	(a1)+,(a6)+			; write sprite width to buffer
		endif

	; --- Sprite link ---
		if yflip&(xflip=0)
		addq.w	#2,a6					; increase total sprites counter
		else
		addq.w	#1,a6					; increase total sprites counter
		endif

	; --- VRAM settings / art tile / flipping ---
		move.w	(a1)+,d2				; get VRAM settings
		add.w	d5,d2					; add base art tile offset of object
		if xflip|yflip
			eori.w	#xflip<<11|yflip<<12,d2		; toggle X-flip ($800) and/or Y-flip ($1000) in VDP
		endif
		move.w	d2,(a6)+				; write VRAM settings to buffer

	; --- X-position ---
		move.w	(a1)+,d2				; get relative X-offset
		if xflip
			neg.w	d2
			move.b	sprite_hflip_table(pc,d6.w),d6
			sub.w	d6,d2				; d0 = flipped X-position
		endif
		add.w	d0,d2					; add X-position
		andi.w	#$1FF,d2				; keep within 512px (screen wrap)
		bne.s	.x					; if non-zero, branch
		addq.w	#1,d2					; force zero X-position to non-zero (avoid unwanted sprite masking)
	.x:	move.w	d2,(a6)+				; write X-position to buffer

	; --- Loop for all pieces in mapping ---
		subq.w	#1,d7
		dbmi	d4,.loopSpritePieces

	.return:
		rts

	endm


; ---------------------------------------------------------------------------
; Subroutine to convert a object mapping frame (with multiple sprite pieces)
; into valid, linked Mega Drive sprites and buffer them, with flipping.
; ---------------------------------------------------------------------------

BuildSpr_Draw:
		lsr.b	#1,d6					; is X-flip flag set?
		bcs.s	BuildSpr_FlipX				; if yes, branch
		lsr.b	#1,d6					; is just the Y-flip flag well?
		bcs.w	BuildSpr_FlipY				; if yes, branch

BuildSpr_Normal:
		buildsprite	0,0
; ---------------------------------------------------------------------------

BuildSpr_FlipX:
		lsr.b	#1,d6					; are both X-flip and Y-flip flags set?
		bcs.s	BuildSpr_FlipXY				; if yes, branch

		buildsprite	1,0
; ---------------------------------------------------------------------------
sprite_hflip_table:
		dc.b   8,   8,   8,   8
		dc.b $10, $10, $10, $10
		dc.b $18, $18, $18, $18
		dc.b $20, $20, $20, $20
		even
; ---------------------------------------------------------------------------

BuildSpr_FlipXY:
		buildsprite	1,1
; ---------------------------------------------------------------------------
sprite_vflip_table:
		dc.b   8, $10, $18, $20
		dc.b   8, $10, $18, $20
		dc.b   8, $10, $18, $20
		dc.b   8, $10, $18, $20
		even
; ---------------------------------------------------------------------------

BuildSpr_FlipY:
		buildsprite	0,1
; End of function BuildSpr_Draw

sub_1B070:
		lsr.b	#1,d6
		bcs.s	loc_1B0C2
		lsr.b	#1,d6
		bcs.w	loc_1B19C

loc_1B07A:
		move.b	(a1)+,d2
		ext.w	d2
		add.w	d1,d2
		cmpi.w	#-32+128,d2
		bls.s	loc_1B0BA
		cmpi.w	#224+128,d2
		bhs.s	loc_1B0BA
		move.w	d2,(a6)+
		move.b	(a1)+,(a6)+
		addq.w	#1,a6
		move.w	(a1)+,d2
		add.w	d5,d2
		move.w	d2,(a6)+
		move.w	(a1)+,d2
		add.w	d0,d2
		cmpi.w	#-32+128,d2
		bls.s	loc_1B0B2
		cmpi.w	#320+128,d2
		bhs.s	loc_1B0B2
		move.w	d2,(a6)+
		subq.w	#1,d7
		dbmi	d4,loc_1B07A
		rts
; ---------------------------------------------------------------------------

loc_1B0B2:
		subq.w	#6,a6
		dbf	d4,loc_1B07A
		rts
; ---------------------------------------------------------------------------

loc_1B0BA:
		addq.w	#5,a1
		dbf	d4,loc_1B07A
		rts
; ---------------------------------------------------------------------------

loc_1B0C2:
		lsr.b	#1,d6
		bcs.s	loc_1B12C

loc_1B0C6:
		move.b	(a1)+,d2
		ext.w	d2
		add.w	d1,d2
		cmpi.w	#-32+128,d2
		bls.s	loc_1B114
		cmpi.w	#224+128,d2
		bhs.s	loc_1B114
		move.w	d2,(a6)+
		move.b	(a1)+,d6
		move.b	d6,(a6)+
		addq.w	#1,a6
		move.w	(a1)+,d2
		add.w	d5,d2
		eori.w	#$800,d2
		move.w	d2,(a6)+
		move.w	(a1)+,d2
		neg.w	d2
		move.b	byte_1B11C(pc,d6.w),d6
		sub.w	d6,d2
		add.w	d0,d2
		cmpi.w	#-32+128,d2
		bls.s	loc_1B10C
		cmpi.w	#320+128,d2
		bhs.s	loc_1B10C
		move.w	d2,(a6)+
		subq.w	#1,d7
		dbmi	d4,loc_1B0C6
		rts
; ---------------------------------------------------------------------------

loc_1B10C:
		subq.w	#6,a6
		dbf	d4,loc_1B0C6
		rts
; ---------------------------------------------------------------------------

loc_1B114:
		addq.w	#5,a1
		dbf	d4,loc_1B0C6
		rts
; ---------------------------------------------------------------------------
byte_1B11C:
		dc.b    8,   8,   8,   8
		dc.b  $10, $10, $10, $10
		dc.b  $18, $18, $18, $18
		dc.b  $20, $20, $20, $20
		even
; ---------------------------------------------------------------------------

loc_1B12C:
		move.b	(a1)+,d2
		ext.w	d2
		neg.w	d2
		move.b	(a1),d6
		move.b	byte_1B18C(pc,d6.w),d6
		sub.w	d6,d2
		add.w	d1,d2
		cmpi.w	#-32+128,d2
		bls.s	loc_1B184
		cmpi.w	#224+128,d2
		bhs.s	loc_1B184
		move.w	d2,(a6)+
		move.b	(a1)+,d6
		move.b	d6,(a6)+
		addq.w	#1,a6
		move.w	(a1)+,d2
		add.w	d5,d2
		eori.w	#$1800,d2
		move.w	d2,(a6)+
		move.w	(a1)+,d2
		neg.w	d2
		move.b	byte_1B11C(pc,d6.w),d6
		sub.w	d6,d2
		add.w	d0,d2
		cmpi.w	#-32+128,d2
		bls.s	loc_1B17C
		cmpi.w	#320+128,d2
		bhs.s	loc_1B17C
		move.w	d2,(a6)+
		subq.w	#1,d7
		dbmi	d4,loc_1B12C
		rts
; ---------------------------------------------------------------------------

loc_1B17C:
		subq.w	#6,a6
		dbf	d4,loc_1B12C
		rts
; ---------------------------------------------------------------------------

loc_1B184:
		addq.w	#5,a1
		dbf	d4,loc_1B12C
		rts
; ---------------------------------------------------------------------------
byte_1B18C:
		dc.b    8, $10, $18, $20
		dc.b    8, $10, $18, $20
		dc.b    8, $10, $18, $20
		dc.b    8, $10, $18, $20
		even
; ---------------------------------------------------------------------------

loc_1B19C:
		move.b	(a1)+,d2
		ext.w	d2
		neg.w	d2
		move.b	(a1)+,d6
		move.b	d6,2(a6)
		move.b	byte_1B18C(pc,d6.w),d6
		sub.w	d6,d2
		add.w	d1,d2
		cmpi.w	#-32+128,d2
		bls.s	loc_1B1EC
		cmpi.w	#224+128,d2
		bhs.s	loc_1B1EC
		move.w	d2,(a6)+
		addq.w	#2,a6
		move.w	(a1)+,d2
		add.w	d5,d2
		eori.w	#$1000,d2
		move.w	d2,(a6)+
		move.w	(a1)+,d2
		add.w	d0,d2
		cmpi.w	#-32+128,d2
		bls.s	loc_1B1E4
		cmpi.w	#320+128,d2
		bhs.s	loc_1B1E4
		move.w	d2,(a6)+
		subq.w	#1,d7
		dbmi	d4,loc_1B19C
		rts
; ---------------------------------------------------------------------------

loc_1B1E4:
		subq.w	#6,a6
		dbf	d4,loc_1B19C
		rts
; ---------------------------------------------------------------------------

loc_1B1EC:
		addq.w	#4,a1
		dbf	d4,loc_1B19C
		rts
; End of function sub_1B070

; ===========================================================================
; ---------------------------------------------------------------------------
; Subroutine to check if an object is off screen
;
; output:
;	d0 = 0 if on screen, 1 if off screen
; ---------------------------------------------------------------------------

ChkObjectVisible:
		move.w	obX(a0),d0				; get object x-position
		sub.w	(v_screenposx).w,d0			; subtract screen x-position
		bmi.s	.offscreen				; branch if object is off screen to the left
		cmpi.w	#screen_width,d0			; is object on screen?
		bge.s	.offscreen				; if not, object is off screen to the right

		move.w	obY(a0),d1				; get object y-position
		sub.w	(v_screenposy).w,d1			; subtract screen y-position
		bmi.s	.offscreen				; branch if object is off screen to the top
		cmpi.w	#screen_height,d1			; is object on screen?
		bge.s	.offscreen				; if not, object is off screen to the bottom

		moveq	#0,d0					; set Z-flag (object on screen)
		rts
; ---------------------------------------------------------------------------

.offscreen:
		moveq	#1,d0					; clear Z-flag (object off screen)
		rts
; End of function ChkObjectVisible


; ===========================================================================
; ---------------------------------------------------------------------------
; Subroutine to check if an object is off screen
; More precise than above subroutine, taking width into account
;
; output:
;	d0 = 0 if on screen, 1 if off screen
; ---------------------------------------------------------------------------

ChkPartiallyVisible:
		moveq	#0,d1					; clear d1 (obActWid is byte-sized)
		move.b	obActWid(a0),d1				; get object's display width
		move.w	obX(a0),d0				; get object x-position
		sub.w	(v_screenposx).w,d0			; subtract screen x-position
		add.w	d1,d0					; add object display width
		bmi.s	.offscreen				; branch if object is off screen to the left
		add.w	d1,d1					; double width for undoing above addition and right-side check
		sub.w	d1,d0					; sub object display width
		cmpi.w	#screen_width,d0			; is object on screen?
		bge.s	.offscreen				; if not, object is off screen to the right

	if FixBugs
		; Fix partial visibility check for height, too
		moveq	#0,d1					; clear d1 (obHeight is byte-sized)
		move.b	obHeight(a0),d1				; get object's height
		move.w	obY(a0),d0				; get object's y-position
		sub.w	(v_screenposy).w,d0			; subtract screen y-position
		add.w	d1,d0					; add object height
		bmi.s	.offscreen				; branch if object is off screen to the top
		add.w	d1,d1					; double height for undoing above addition and for bottom-side check
		sub.w	d1,d0					; subtract object height
		cmpi.w	#screen_height,d1			; is object on screen?
		bge.s	.offscreen				; if not, object is off screen to the bottom
	else
		move.w	obY(a0),d1				; get object y-position
		sub.w	(v_screenposy).w,d1			; subtract screen y-position
		bmi.s	.offscreen				; branch if object is off screen to the top
		cmpi.w	#screen_height,d1			; is object on screen?
		bge.s	.offscreen				; if not, object is off screen to the bottom
	endif

		moveq	#0,d0					; set Z-flag (object on screen)
		rts
; ---------------------------------------------------------------------------

.offscreen:
		moveq	#1,d0					; clear Z-flag (object off screen)
		rts
; End of function ChkPartiallyVisible
; ===========================================================================