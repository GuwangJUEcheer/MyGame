package com.mxw.uifl.controls.itemRenderer
{
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import com.mxw.uifl.base.controls.MLabel;
   import com.yahoo.astra.fl.controls.treeClasses.TreeDataProvider;
   import fl.controls.listClasses.ICellRenderer;
   import fl.controls.listClasses.ListData;
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   
   public class QuestionTreeItemRenderer extends Sprite implements ICellRenderer
   {
      
      private var _listData:ListData;
      
      private var _data:Object;
      
      private var _background:DisplayObject;
      
      private var _textField:MLabel;
      
      private var _icon:DisplayObject;
      
      private var _selected:Boolean;
      
      public function QuestionTreeItemRenderer()
      {
         super();
         this.createLabel();
         buttonMode = true;
         useHandCursor = true;
      }
      
      public function setSize(param1:Number, param2:Number) : void
      {
      }
      
      private function createLeafIcon() : void
      {
         this._icon = new LeafIconF();
         addChild(this._icon);
      }
      
      public function set listData(param1:ListData) : void
      {
         this._listData = param1;
         if(this.data.nodeType == TreeDataProvider.BRANCH_NODE)
         {
            this._textField.color = UIConfig.UI_ORANGE;
            if(this._icon)
            {
               if(!(this._icon is BranchButton) && this._icon.parent == this)
               {
                  removeChild(this._icon);
                  this.cteateBranchIcon();
               }
            }
            else
            {
               this.cteateBranchIcon();
            }
            this._icon.x = 2;
            if(this.data.nodeState == TreeDataProvider.OPEN_NODE)
            {
               MButton3(this._icon).selected = true;
            }
            else
            {
               MButton3(this._icon).selected = false;
            }
            this._textField.x = this._icon.x + this._icon.width + UIConfig.CONTENT_GAP;
            this.drawBackground(BranchBgSkinF);
         }
         else
         {
            this._textField.color = 16777215;
            if(Boolean(this._icon) && Boolean(this._icon.parent))
            {
               removeChild(this._icon);
            }
            this._icon = null;
            this._textField.x = 16;
            if(this._selected)
            {
               this.drawBackground(MSelected_background1);
            }
            else
            {
               this.drawBackground(BlankSkinF);
            }
         }
         this._textField.htmlText = this._listData.label;
         this.drawLayout();
      }
      
      private function cteateBranchIcon() : void
      {
         this._icon = new BranchButton();
         addChild(this._icon);
      }
      
      public function get selected() : Boolean
      {
         return this._selected;
      }
      
      protected function drawLayout() : void
      {
         if(!this._background)
         {
            return;
         }
         this._textField.width = this._listData.owner.width - this._textField.x - 24;
         this._background.width = this._listData.owner.width - 20;
         if(this.data.nodeType == TreeDataProvider.LEAF_NODE)
         {
            this._background.height = 20;
            this._background.y = 0;
            this._textField.y = 0;
         }
         else
         {
            this._background.height = 24;
            this._background.y = -1;
            this._icon.y = 2;
            this._textField.y = 1;
         }
      }
      
      private function createLabel() : void
      {
         this._textField = new MGlowLabel();
         this._textField.adjustContent = false;
         this._textField.enableScrollText = true;
         this._textField.height = 20;
         addChild(this._textField);
      }
      
      protected function drawBackground(param1:Class) : void
      {
         if(this._background)
         {
            if(!(this._background is param1) && this._background.parent == this)
            {
               removeChild(this._background);
               this._background = new param1();
               addChildAt(this._background,0);
            }
         }
         else
         {
            this._background = new param1();
            addChildAt(this._background,0);
         }
      }
      
      public function set data(param1:Object) : void
      {
         if(this._data != param1)
         {
            this._data = param1;
         }
      }
      
      public function get listData() : ListData
      {
         return this._listData;
      }
      
      public function get data() : Object
      {
         return this._data;
      }
      
      public function setMouseState(param1:String) : void
      {
      }
      
      public function set selected(param1:Boolean) : void
      {
         if(this._selected != param1)
         {
            this._selected = param1;
            if(this.data.nodeType == TreeDataProvider.LEAF_NODE)
            {
               if(this._selected)
               {
                  this.drawBackground(MSelected_background1);
               }
               else
               {
                  this.drawBackground(BlankSkinF);
               }
               this.drawLayout();
            }
         }
      }
   }
}

