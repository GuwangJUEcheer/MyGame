package com.mxw.uifl.controls.skill
{
   import com.mxw.common.ui.Style;
   import com.mxw.uifl.base.events.MSpriteEvent;
   import com.mxw.uifl.base.managers.DragManager;
   import com.mxw.uifl.utils.SkillUtil;
   import flash.display.Sprite;
   
   public class SkillPane5 extends SkillPane
   {
      
      private static const CELL_START_X:int = 19;
      
      private static const CELL_START_Y:int = 43;
      
      private static const CELL_GAP:int = 5;
      
      public var cell0:SkillCell;
      
      public var cell1:SkillCell;
      
      public var cell2:SkillCell;
      
      public var cell3:SkillCell;
      
      public var cell4:SkillCell;
      
      public var cell5:SkillCell;
      
      public var cell6:SkillCell;
      
      public var cell7:SkillCell;
      
      public var arrow2:Sprite;
      
      public var arrow4:Sprite;
      
      private var paneBackground:Sprite;
      
      public function SkillPane5()
      {
         var _loc1_:SkillCell = null;
         super();
         this.createBackground();
         this.createCells();
         cells = [this.cell0,this.cell1,this.cell2,this.cell3,this.cell4,this.cell5,this.cell6,this.cell7];
         arrows = [null,null,this.arrow2,null,this.arrow4,null,null,null];
         this.arrow2.filters = Style.getDisableFilter();
         this.arrow4.filters = Style.getDisableFilter();
         for each(_loc1_ in cells)
         {
            _loc1_.addEventListener(MSpriteEvent.MSPRITE_DOWN,this.onDownCell);
            _loc1_.addEventListener(MSpriteEvent.MSPRITE_UP,this.onUpCell);
            _loc1_.addEventListener(MSpriteEvent.MSPRITE_OUT,this.onOutCell);
         }
      }
      
      private function createBackground() : void
      {
         this.paneBackground = new SkillWindowMPane_background();
         this.paneBackground.width = 230;
         this.paneBackground.height = 390;
         this.paneBackground.mouseEnabled = false;
         addChild(this.paneBackground);
      }
      
      private function createCells() : void
      {
         this.cell0 = this.createCell(0);
         this.cell1 = this.createCell(1);
         this.cell2 = this.createCell(2);
         this.cell3 = this.createCell(3);
         this.cell4 = this.createCell(4);
         this.cell5 = this.createCell(5);
         this.cell6 = this.createCell(6);
         this.cell7 = this.createCell(7);
         this.arrow2 = this.createArrow(this.cell1);
         this.arrow4 = this.createArrow(this.cell3);
      }
      
      private function createCell(param1:int) : SkillCell
      {
         var _loc2_:SkillCell = new SkillCellF();
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         if(param1 == 0)
         {
            _loc3_ = 0;
            _loc4_ = 0;
         }
         else if(param1 == 1 || param1 == 2)
         {
            _loc3_ = 1;
            _loc4_ = param1 == 2 ? 1 : 0;
         }
         else if(param1 == 3 || param1 == 4)
         {
            _loc3_ = 2;
            _loc4_ = param1 == 4 ? 1 : 0;
         }
         else if(param1 == 5 || param1 == 6)
         {
            _loc3_ = 3;
            _loc4_ = param1 == 6 ? 1 : 0;
         }
         else
         {
            _loc3_ = 0;
            _loc4_ = 1;
         }
         _loc2_.x = CELL_START_X + _loc3_ * (_loc2_.width + CELL_GAP);
         _loc2_.y = CELL_START_Y + _loc4_ * (_loc2_.height + 24);
         addChild(_loc2_);
         return _loc2_;
      }
      
      private function createArrow(param1:SkillCell) : Sprite
      {
         var _loc2_:Sprite = new SkillArrow1();
         _loc2_.x = param1.x + (param1.width - _loc2_.width) / 2;
         _loc2_.y = param1.y + param1.height + 2;
         _loc2_.mouseEnabled = false;
         addChild(_loc2_);
         return _loc2_;
      }
      
      override public function setDefaultSkill() : void
      {
         if(this.cell0.getCellValue())
         {
            setSelectedCell(this.cell0);
         }
      }
      
      private function onDownCell(param1:MSpriteEvent) : void
      {
         setSelectedCell(param1.currentTarget as SkillCell);
         var _loc2_:Object = param1.currentTarget.getCellValue();
         if(dragManager.dragData == null && _loc2_ && _loc2_.type == SkillUtil.TYPE_ACTIVE && _loc2_.floor > 0 && _isMyself)
         {
            param1.currentTarget.addEventListener(MSpriteEvent.MSPRITE_MOVE,this.onItemMove,false,0,true);
         }
      }
      
      private function onItemMove(param1:MSpriteEvent) : void
      {
         dragManager.createDragDataProxy(stage,param1.currentTarget.icon,param1.currentTarget.getCellValue(),DragManager.SKILL_WINDOW);
         param1.currentTarget.removeEventListener(MSpriteEvent.MSPRITE_MOVE,this.onItemMove);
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

