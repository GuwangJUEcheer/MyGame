package com.mxw.uifl.controls.skill
{
   import com.mxw.common.ui.Style;
   import com.mxw.uifl.base.events.MSpriteEvent;
   import com.mxw.uifl.base.managers.DragManager;
   import com.mxw.uifl.utils.SkillUtil;
   import flash.display.Sprite;
   
   public class SkillPane3 extends SkillPane
   {
      
      public var cell10:SkillCell;
      
      public var cell12:SkillCell;
      
      public var arrow1:Sprite;
      
      public var cell11:SkillCell;
      
      public var arrow4:Sprite;
      
      public var arrow5:Sprite;
      
      public var arrow6:Sprite;
      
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
      
      public var arrow2:Sprite;
      
      public var arrow11:Sprite;
      
      public var arrow10:Sprite;
      
      public var arrow8:Sprite;
      
      public var arrow12:Sprite;
      
      public function SkillPane3()
      {
         var _loc1_:Sprite = null;
         var _loc2_:SkillCell = null;
         super();
         cells = [this.cell0,this.cell1,this.cell2,this.cell3,this.cell4,this.cell5,this.cell6,this.cell7,this.cell8,this.cell9,this.cell10,this.cell11,this.cell12];
         arrows = [null,this.arrow1,this.arrow2,null,this.arrow4,this.arrow5,this.arrow6,null,this.arrow8,null,this.arrow10,this.arrow11,this.arrow12];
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
      
      private function onItemMove(param1:MSpriteEvent) : void
      {
         dragManager.createDragDataProxy(stage,param1.currentTarget.icon,param1.currentTarget.getCellValue(),DragManager.SKILL_WINDOW);
         param1.currentTarget.removeEventListener(MSpriteEvent.MSPRITE_MOVE,this.onItemMove);
      }
      
      private function onDownCell(param1:MSpriteEvent) : void
      {
         setSelectedCell(param1.currentTarget as SkillCell);
         var _loc2_:Object = param1.currentTarget.getCellValue();
         if(Boolean(dragManager.dragData == null && _loc2_ && _loc2_.type == SkillUtil.TYPE_ACTIVE) && Boolean(_loc2_.floor > 0) && _isMyself)
         {
            param1.currentTarget.addEventListener(MSpriteEvent.MSPRITE_MOVE,this.onItemMove,false,0,true);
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
      
      override public function setDefaultSkill() : void
      {
         if(this.cell0.getCellValue())
         {
            setSelectedCell(this.cell0);
         }
      }
      
      private function onOutCell(param1:MSpriteEvent) : void
      {
         param1.target.removeEventListener(MSpriteEvent.MSPRITE_MOVE,this.onItemMove);
      }
   }
}

