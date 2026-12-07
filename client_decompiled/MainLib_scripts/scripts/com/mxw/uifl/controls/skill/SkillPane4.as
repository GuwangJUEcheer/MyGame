package com.mxw.uifl.controls.skill
{
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.Style;
   import com.mxw.uifl.base.events.MSpriteEvent;
   import com.mxw.uifl.base.managers.DragManager;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.utils.SkillUtil;
   import flash.display.Sprite;
   import flash.text.TextField;
   
   public class SkillPane4 extends SkillPane
   {
      
      public var cell10:SkillCell;
      
      public var arrow1:Sprite;
      
      public var cell11:SkillCell;
      
      public var arrow3:Sprite;
      
      public var arrow5:Sprite;
      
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
      
      public var arrow7:Sprite;
      
      private var fuqiSkill:TextField;
      
      private var jiazuSkill:TextField;
      
      public function SkillPane4()
      {
         var _loc1_:Sprite = null;
         var _loc2_:SkillCell = null;
         super();
         this.newCell();
         this.newTextField();
         this.setCellXY();
         cells = [this.cell0,this.cell1,this.cell2,this.cell3,this.cell4,this.cell5,this.cell6,this.cell7,this.cell8,this.cell9,this.cell10,this.cell11];
         arrows = [null,this.arrow1,null,this.arrow3,null,this.arrow5,null,this.arrow7];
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
      
      override public function setDefaultSkill() : void
      {
         if(this.cell0.getCellValue())
         {
            setSelectedCell(this.cell0);
         }
      }
      
      private function newTextField() : void
      {
         this.jiazuSkill = new TextField();
         this.jiazuSkill.mouseEnabled = this.jiazuSkill.selectable = false;
         this.jiazuSkill.width = 60;
         this.jiazuSkill.height = 20;
         this.jiazuSkill.htmlText = "<font color=\"#ff9100\">" + LangUtil.get("FAMILLY_SKILL_WINDOW") + "</font>";
         addChild(this.jiazuSkill);
         this.fuqiSkill = new TextField();
         this.fuqiSkill.mouseEnabled = this.fuqiSkill.selectable = false;
         this.fuqiSkill.width = 60;
         this.fuqiSkill.height = 20;
         this.fuqiSkill.htmlText = LangUtil.get("CONSOR_CELL_PANE_FUQI_WUXUE");
         addChild(this.fuqiSkill);
         this.jiazuSkill.filters = this.fuqiSkill.filters = BaseUtil.getGlowFilter();
      }
      
      private function newCell() : void
      {
         this.cell8 = new SkillCellF();
         this.cell8.x = 19;
         this.cell8.y = 210;
         addChild(this.cell8);
         this.cell9 = new SkillCellF();
         this.cell9.x = this.cell8.x + this.cell8.width + 5;
         this.cell9.y = 210;
         addChild(this.cell9);
         this.cell10 = new SkillCellF();
         this.cell10.x = this.cell9.x + this.cell9.width + 5;
         this.cell10.y = 210;
         addChild(this.cell10);
         this.cell11 = new SkillCellF();
         this.cell11.x = this.cell10.x + this.cell10.width + 5;
         this.cell11.y = 210;
         addChild(this.cell11);
      }
      
      private function onUpCell(param1:MSpriteEvent) : void
      {
         param1.target.removeEventListener(MSpriteEvent.MSPRITE_MOVE,this.onItemMove);
         if(dragManager.dragData)
         {
            dragManager.removeDragDataProxy();
         }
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
      
      private function setCellXY() : void
      {
         this.cell0.x = 19;
         this.cell0.y = this.cell2.y = this.cell4.y = this.cell6.y = 43;
         this.cell2.x = this.cell0.x + this.cell0.width + 5;
         this.cell4.x = this.cell2.x + this.cell2.width + 5;
         this.cell6.x = this.cell4.x + this.cell4.width + 5;
         this.arrow1.x = this.cell0.x + (this.cell0.width - this.arrow1.width) / 2;
         this.arrow1.y = this.cell0.y + this.cell0.height - 7;
         this.arrow3.x = this.cell2.x + (this.cell2.width - this.arrow3.width) / 2;
         this.arrow3.y = this.cell2.y + this.cell2.height - 7;
         this.arrow5.x = this.cell4.x + (this.cell4.width - this.arrow5.width) / 2;
         this.arrow5.y = this.cell4.y + this.cell4.height - 7;
         this.arrow7.x = this.cell6.x + (this.cell6.width - this.arrow7.width) / 2;
         this.arrow7.y = this.cell6.y + this.cell6.height - 7;
         this.cell1.x = this.cell0.x;
         this.cell1.y = this.cell0.y + this.cell0.height + 24;
         this.cell3.y = this.cell5.y = this.cell7.y = this.cell1.y;
         this.cell3.x = this.cell1.x + this.cell1.width + 5;
         this.cell5.x = this.cell3.x + this.cell3.width + 5;
         this.cell7.x = this.cell5.x + this.cell5.width + 5;
         this.jiazuSkill.x = this.cell0.x;
         this.jiazuSkill.y = this.cell0.y - this.jiazuSkill.height - 4;
         this.fuqiSkill.x = this.cell8.x;
         this.fuqiSkill.y = this.cell8.y - this.fuqiSkill.height - 4;
      }
      
      private function onOutCell(param1:MSpriteEvent) : void
      {
         param1.target.removeEventListener(MSpriteEvent.MSPRITE_MOVE,this.onItemMove);
      }
   }
}

