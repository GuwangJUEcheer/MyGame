package com.mxw.uifl.controls.cashShop
{
   import com.mxw.common.ImgUtil;
   import com.mxw.common.tools.ImgType;
   import com.mxw.uifl.base.utils.BaseUtil;
   import fl.containers.ScrollPane;
   import fl.controls.ScrollPolicy;
   import flash.display.Sprite;
   import flash.utils.clearTimeout;
   import flash.utils.setTimeout;
   
   public class RongYuPanel extends Sprite
   {
      
      private var items:Array;
      
      private var clearTm:int;
      
      private var itemScrollPane:ScrollPane;
      
      private var itemContainer:Sprite;
      
      private var cells:Array;
      
      private var index:int;
      
      public function RongYuPanel()
      {
         super();
         this.itemContainer = new Sprite();
         this.itemScrollPane = new ScrollPane();
         this.itemScrollPane.x = 3;
         this.itemScrollPane.y = 2;
         this.itemScrollPane.width = 608;
         this.itemScrollPane.height = 308;
         this.itemScrollPane.horizontalScrollPolicy = ScrollPolicy.OFF;
         this.itemScrollPane.verticalScrollPolicy = ScrollPolicy.ON;
         this.itemScrollPane.source = this.itemContainer;
         addChild(this.itemScrollPane);
      }
      
      private function removeItemContainerChildren() : void
      {
         var _loc1_:RongYuItemCell = null;
         if(Boolean(this.cells) && this.cells.length > 0)
         {
            for each(_loc1_ in this.cells)
            {
               if(_loc1_)
               {
                  _loc1_.removeAllChild();
               }
            }
         }
         if(this.itemContainer)
         {
            BaseUtil.removeAllChild(this.itemContainer);
         }
      }
      
      public function resetScrollPanePosition() : void
      {
         if(this.itemScrollPane)
         {
            this.itemScrollPane.update();
            this.itemScrollPane.verticalScrollPosition = 0;
         }
      }
      
      private function delayLoadData(param1:Object, param2:int) : void
      {
         var _loc3_:RongYuItemCell = null;
         if(param2 >= this.items.length)
         {
            this.resetScrollPanePosition();
            clearTimeout(this.clearTm);
         }
         else
         {
            _loc3_ = new RongYuItemCell();
            _loc3_.data = param1;
            _loc3_.y = _loc3_.height * param2;
            this.itemContainer.addChild(_loc3_);
            this.cells.push(_loc3_);
            param2 += 1;
            clearTimeout(this.clearTm);
            this.clearTm = setTimeout(this.delayLoadData,50,this.items[param2],param2);
         }
      }
      
      public function setData() : void
      {
         var _loc2_:Object = null;
         this.removeItemContainerChildren();
         this.items = [];
         this.cells = [];
         this.index = 0;
         var _loc1_:Object = ImgUtil.getImg(ImgType.MuyeBattle,"shop");
         if(_loc1_)
         {
            for each(_loc2_ in _loc1_)
            {
               this.items.push(_loc2_);
            }
         }
         this.clearTm = setTimeout(this.delayLoadData,50,this.items[this.index],this.index);
      }
   }
}

