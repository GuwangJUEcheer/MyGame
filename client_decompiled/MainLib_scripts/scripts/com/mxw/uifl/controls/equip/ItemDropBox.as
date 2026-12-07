package com.mxw.uifl.controls.equip
{
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MUIComponent;
   import com.mxw.uifl.controls.component.SimpleItemCell;
   import flash.display.DisplayObject;
   
   public class ItemDropBox extends MUIComponent
   {
      
      public var arrow:DisplayObject;
      
      public var dropBtn:MButton3;
      
      public var itemCell:SimpleItemCell;
      
      private var _showResult:Boolean;
      
      public var resultCell:SimpleItemCell;
      
      public function ItemDropBox(param1:Boolean = false)
      {
         this._showResult = param1;
         super();
      }
      
      override protected function updateDisplayList() : void
      {
         super.updateDisplayList();
         this.dropBtn.x = (_width - this.dropBtn.width) / 2;
         this.dropBtn.y = 10;
         this.itemCell.x = (_width - this.itemCell.width) / 2;
         this.itemCell.y = this.dropBtn.y + this.dropBtn.height + 5;
         this.arrow.x = (_width - this.arrow.width) / 2;
         this.arrow.y = this.itemCell.y + this.itemCell.height;
         this.arrow.height = this._showResult ? _height - 127 : _height - this.arrow.y - 10;
         if(this.resultCell)
         {
            this.resultCell.x = (_width - this.resultCell.width) / 2;
            this.resultCell.y = this.arrow.y + this.arrow.height;
         }
      }
      
      override protected function createChildren() : void
      {
         setSize(83,175);
         setSkin(MPane_background);
         this.dropBtn = new MButtonF();
         this.dropBtn.width = UIConfig.btn_width_four;
         addChild(this.dropBtn);
         this.itemCell = new SimpleItemCell();
         addChild(this.itemCell);
         this.arrow = new ItemArrow();
         addChild(this.arrow);
         if(this._showResult)
         {
            this.resultCell = new SimpleItemCell();
            addChild(this.resultCell);
         }
      }
   }
}

