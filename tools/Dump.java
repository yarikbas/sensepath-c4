import com.structurizr.Workspace;
import com.structurizr.dsl.StructurizrDslParser;
import com.structurizr.model.*;
import com.structurizr.view.*;
import java.io.File;
public class Dump {
  static String n(Element e){ return e==null?"?":e.getName(); }
  public static void main(String[] a) throws Exception {
    StructurizrDslParser p = new StructurizrDslParser();
    p.parse(new File(a[0]));
    Workspace w = p.getWorkspace();
    System.out.println("PARSED OK: " + w.getName());
    for (View v : w.getViews().getViews()) {
      if (!(v instanceof ModelView)) continue;
      ModelView mv=(ModelView)v;
      System.out.println("\n== " + v.getKey() + " | " + v.getTitle());
      for (ElementView ev : mv.getElements()) { Element e=ev.getElement(); String t="";
        if (e instanceof Container) t=((Container)e).getTechnology(); if (e instanceof Component) t=((Component)e).getTechnology();
        if (e instanceof DeploymentNode) t=((DeploymentNode)e).getTechnology(); if (e instanceof InfrastructureNode) t=((InfrastructureNode)e).getTechnology();
        System.out.println("  E " + e.getClass().getSimpleName()+": "+n(e) + " [" + (t==null?"":t) + "] :: " + e.getDescription()); }
      java.util.List<RelationshipView> rvs = new java.util.ArrayList<>(mv.getRelationships());
      rvs.sort((x,y)-> String.valueOf(x.getOrder()).compareTo(String.valueOf(y.getOrder())));
      for (RelationshipView rv : rvs) { Relationship r=rv.getRelationship();
        System.out.println("  R " + (rv.getOrder()==null?"":rv.getOrder()+". ") + n(r.getSource()) + " -> " + n(r.getDestination()) + " : " + (rv.getDescription()!=null&&!rv.getDescription().isEmpty()?rv.getDescription():r.getDescription()) + " [" + (r.getTechnology()==null?"":r.getTechnology()) + "]" + (r.getTags().contains("Async")?" ASYNC":"")); }
    }
  }
}
