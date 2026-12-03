package com.mxw.uifl.controls.skill
{
   import com.mxw.common.ui.Style;
   import com.mxw.uifl.base.events.MSpriteEvent;
   import com.mxw.uifl.base.managers.DragManager;
   import com.mxw.uifl.utils.SkillUtil;
   import flash.display.Sprite;
   
   public class SkillPane1 extends SkillPane
   {
      
      public var cell10:SkillCell;
      
      public var cell12:SkillCell;
      
      public var cell14:SkillCell;
      
      public var cell11:SkillCell;
      
      public var cell13:SkillCell;
      
      public var cell0:SkillCell;
      
      public var cell1:SkillCell;
      
      public var cell2:SkillCell;
      
      public var cell3:SkillCell;
      
      public var cell4:SkillCell;
      
      public var cell5:SkillCell;
      
      public var cell6:SkillCell;
      
      public var cell7:SkillCell;
      
      public var cell8:SkillCell;
      
      public var cell9:SkillCell;
      
      public var arrow1:Sprite;
      
      public var arrow2:Sprite;
      
      public var arrow3:Sprite;
      
      public var arrow4:Sprite;
      
      public var arrow5:Sprite;
      
      public var arrow7:Sprite;
      
      public var arrow8:Sprite;
      
      public var arrow9:Sprite;
      
      public var arrow10:Sprite;
      
      public var arrow11:Sprite;
      
      public var arrow12:Sprite;
      
      public var arrow13:Sprite;
      
      public var arrow14:Sprite;
      
      public function SkillPane1()
      {
         var _loc1_:Sprite = null;
         var _loc2_:SkillCell = null;
         super();
         cells = [this.cell0,this.cell1,this.cell2,this.cell3,this.cell4,this.cell5,this.cell6,this.cell7,this.cell8,this.cell9,this.cell10,this.cell11,this.cell12,this.cell13,this.cell14];
         arrows = [null,this.arrow1,this.arrow2,this.arrow3,this.arrow4,this.arrow5,null,this.arrow7,this.arrow8,this.arrow9,this.arrow10,this.arrow11,this.arrow12,this.arrow13,this.arrow14];
         for each(_loc1_ in arrows)
         {
            if(_loc1_)
            {
               _loc1_.filters = Style.getDisableFilter();
            }
         }
         for each(_loc2_ in cells)
         {
            _loc2_.addEventListener(MSpriteEvent.MSPRITE_DOWN,this.onDownCell);
            _loc2_.addEventListener(MSpriteEvent.MSPRITE_UP,this.onUpCell);
            _loc2_.addEventListener(MSpriteEvent.MSPRITE_OUT,this.onOutCell);
         }
      }
      
      override public function setDefaultSkill() : void
      {
         if(this.cell0.getCellValue())
         {
            setSelectedCell(this.cell0);
         }
      }
      
      private function onItemMove(param1:MSpriteEvent) : void
      {
         dragManager.createDragDataProxy(stage,param1.currentTarget.icon,param1.currentTarget.getCellValue(),DragManager.SKILL_WINDOW);
         param1.currentTarget.removeEventListener(MSpriteEvent.MSPRITE_MOVE,this.onItemMove);
      }
      
      private function onDownCell(param1:MSpriteEvent) : void
      {
         setSelectedCell(param1.currentTarget as SkillCell);
         var _loc2_:Object = param1.currentTarget.getCellValue();
         if(_loc2_)
         {
            if(dragManager.dragData == null && _loc2_.type == SkillUtil.TYPE_ACTIVE && _loc2_.floor > 0 && _isMyself)
            {
               param1.currentTarget.addEventListener(MSpriteEvent.MSPRITE_MOVE,this.onItemMove,false,0,true);
            }
         }
      }
      
      override public function setData(param1:Array, param2:Boolean) : void
      {
         var _loc3_:Object = null;
         super.setData(param1,param2);
         showAnimationSkills = [];
         for each(_loc3_ in param1)
         {
            if(showAnimationSkills.length < 3 && _loc3_.type == SkillUtil.TYPE_ACTIVE)
            {
               showAnimationSkills.push(_loc3_.id);
            }
         }
      }
      
      private function onUpCell(param1:MSpriteEvent) : void
      {
         param1.target.removeEventListener(MSpriteEvent.MSPRITE_MOVE,this.onItemMove);
         if(dragManager.dragData)
         {
            dragManager.removeDragDataProxy();
         }
      }
      
      private function onOutCell(param1:MSpriteEvent) : void
      {
         param1.target.removeEventListener(MSpriteEvent.MSPRITE_MOVE,this.onItemMove);
      }
   }
}

